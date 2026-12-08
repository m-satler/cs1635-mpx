import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:tflite_flutter/tflite_flutter.dart';

import '../models/bird_identification.dart';

class BirdNetService {
  Interpreter? _interpreter;

  static const int _segmentSize = 144000;
  static const int _labelCount = 6362;
  static const int _minimumSegmentSize = 72000;

  bool get isLoaded => _interpreter != null;

  Future<void> loadModel() async {
    try {
      debugPrint('Loading BirdNET model...');

      _interpreter = await Interpreter.fromAsset(
        'assets/models/birdnet.tflite',
      );

      _interpreter!.allocateTensors();

      debugPrint('BirdNET tensors allocated successfully!');

      debugPrint('BirdNET model loaded successfully!');

      final inputs = _interpreter!.getInputTensors();
      final outputs = _interpreter!.getOutputTensors();

      for (var i = 0; i < inputs.length; i++) {
        debugPrint(
          'INPUT $i: ${inputs[i].name}, '
          'Shape: ${inputs[i].shape}, '
          'Type: ${inputs[i].type}',
        );
      }

      for (var i = 0; i < outputs.length; i++) {
        debugPrint(
          'OUTPUT $i: ${outputs[i].name}, '
          'Shape: ${outputs[i].shape}, '
          'Type: ${outputs[i].type}',
        );
      }
    } catch (e) {
      debugPrint('BirdNET loading failed: $e');
      rethrow;
    }
  }

  // Convert raw model output into a probability.
  double _sigmoid(double value) {
    return 1.0 / (1.0 + exp(-value));
  }

  // Convert recording date into BirdNET's week format.
  int _getBirdNetWeek(DateTime date) {
    final dayOfYear = date.difference(DateTime(date.year, 1, 1)).inDays + 1;

    return ((dayOfYear - 1) / 7.6).floor() + 1;
  }

  // Prepare BirdNET's six metadata values.
  List<double> _createMetadata({
    required double latitude,
    required double longitude,
    required int week,
  }) {
    double encodedWeek;

    if (week >= 1 && week <= 48) {
      encodedWeek = cos(week * 7.5 * pi / 180) + 1;
    } else {
      encodedWeek = -1;
    }

    final hasLocation = latitude != -1 && longitude != -1;
    final hasWeek = encodedWeek != -1;

    final mask = hasLocation ? 1.0 : 0.0;

    return [latitude, longitude, encodedWeek, mask, mask, hasWeek ? 1.0 : 0.0];
  }

  Future<List<BirdIdentification>> identifyAudio({
    required Float32List audio,
    required List<String> labels,
    required DateTime recordedAt,
    double latitude = -1,
    double longitude = -1,
    double minConfidence = 0.1,
  }) async {
    if (_interpreter == null) {
      throw StateError('BirdNET model has not been loaded.');
    }

    if (labels.length != _labelCount) {
      throw ArgumentError(
        'Expected $_labelCount labels, '
        'but received ${labels.length}.',
      );
    }

    if (audio.length < _minimumSegmentSize) {
      debugPrint('Recording is too short for BirdNET analysis.');
      return [];
    }

    final metadata = _createMetadata(
      latitude: latitude,
      longitude: longitude,
      week: _getBirdNetWeek(recordedAt),
    );

    final metadataInput = [metadata];

    // Store the highest score for each species across segments.
    final Map<int, double> bestScores = {};

    int segmentNumber = 0;

    // Process the recording in 3-second segments.
    for (int offset = 0; offset < audio.length; offset += _segmentSize) {
      final remaining = audio.length - offset;

      // Ignore a final segment shorter than 1.5 seconds.
      if (remaining < _minimumSegmentSize) {
        break;
      }

      // Create a 3-second segment.
      // Any missing samples at the end are zero-padded.
      final segment = Float32List(_segmentSize);

      final copyLength = min(remaining, _segmentSize);

      segment.setRange(0, copyLength, audio, offset);

      final audioInput = [segment];
      final modelOutput = [List<double>.filled(_labelCount, 0.0)];

      debugPrint('Checking BirdNET input shapes...');

      final inputs = _interpreter!.getInputTensors();
      final outputs = _interpreter!.getOutputTensors();

      debugPrint('Audio input shape: ${inputs[0].shape}');
      debugPrint('Metadata input shape: ${inputs[1].shape}');
      debugPrint('Output shape: ${outputs[0].shape}');

      debugPrint('Audio segment length: ${segment.length}');
      debugPrint('Metadata length: ${metadata.length}');

      // Run both model inputs together.
      _interpreter!.runForMultipleInputs(
        [audioInput, metadataInput],
        {0: modelOutput},
      );

      segmentNumber++;

      // Process all 6,362 species scores.
      for (int i = 0; i < _labelCount; i++) {
        final confidence = _sigmoid(modelOutput[0][i]);

        final previousScore = bestScores[i] ?? 0.0;

        if (confidence > previousScore) {
          bestScores[i] = confidence;
        }
      }

      debugPrint('BirdNET processed segment $segmentNumber');
    }

    // Sort species by highest confidence.
    final sortedScores = bestScores.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final identifications = <BirdIdentification>[];

    for (final entry in sortedScores) {
      if (entry.value < minConfidence) {
        break;
      }

      final label = labels[entry.key];

      // Ignore non-bird classifications.
      if (label == 'Human_Human' ||
          label == 'Non-bird_Non-bird' ||
          label == 'Noise_Noise') {
        continue;
      }

      identifications.add(BirdIdentification.fromLabel(label, entry.value));

      // Return the top 10 species.
      if (identifications.length >= 10) {
        break;
      }
    }

    debugPrint(
      'BirdNET identification completed. '
      'Segments: $segmentNumber, '
      'Species detected: ${identifications.length}',
    );

    for (final bird in identifications) {
      debugPrint('${bird.commonName}: ${bird.confidencePercentage}');
    }

    return identifications;
  }

  void dispose() {
    _interpreter?.close();
    _interpreter = null;
  }
}
