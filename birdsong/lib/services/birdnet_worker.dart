import 'dart:math';

import 'package:flutter/foundation.dart';

import 'package:tflite_flutter/tflite_flutter.dart';

import '../models/bird_identification.dart';
import 'wav_audio_reader.dart';

class BirdNetWorker {
  static const int segmentSize = 96000;
  static const int minimumSegmentSize = 72000;

  static Future<List<BirdIdentification>> identify({
    required String filePath,
    required Uint8List modelBytes,
    required List<String> labels,
    double minConfidence = 0.1,
  }) async {
    Interpreter? interpreter;

    try {
      // Read WAV audio inside the worker isolate.
      final audio = await WavAudioReader.readAudio(filePath);

      if (audio.length < minimumSegmentSize) {
        return [];
      }

      // Create the native TensorFlow Lite interpreter
      // inside the worker isolate.
      interpreter = Interpreter.fromBuffer(modelBytes);

      interpreter.allocateTensors();

      final outputs = interpreter.getOutputTensors();
      final int labelCount = outputs[0].shape[1];
      if (labels.length != labelCount) {
        throw ArgumentError(
          'Label count mismatch. '
          'Model: $labelCount, Labels: ${labels.length}',
        );
      }

      final bestScores = <int, double>{};

      // Process audio in 3-second segments.
      for (int offset = 0; offset < audio.length; offset += segmentSize) {
        final remaining = audio.length - offset;

        if (remaining < minimumSegmentSize) {
          break;
        }

        final segment = Float32List(segmentSize);

        final copyLength = min(remaining, segmentSize);

        segment.setRange(0, copyLength, audio, offset);

        final audioInput = [segment];

        final inferenceOutputs = {
          0: [List<double>.filled(labelCount, 0.0)],
          1: [List<double>.filled(outputs[1].shape[1], 0.0)],
        };
        try {
          interpreter.allocateTensors();
        } catch (e) {
          print(e);
        }

        try {
          interpreter.runForMultipleInputs([audioInput], inferenceOutputs);
        } catch (e, stackTrace) {
          print('INFERENCE ERROR: $e');
          print('STACK TRACE: $stackTrace');
          rethrow;
        }

        // Keep the highest confidence per species.
        for (int i = 0; i < labelCount; i++) {
          final classifications = inferenceOutputs[0] as List<List<double>>;

          final confidence = classifications[0][i];
          final previous = bestScores[i] ?? 0.0;

          if (confidence > previous) {
            bestScores[i] = confidence;
          }
        }
      }

      // Sort by confidence.
      final sortedScores = bestScores.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));

      final identifications = <BirdIdentification>[];

      for (final entry in sortedScores) {
        if (entry.value < minConfidence) {
          break;
        }

        final label = labels[entry.key];

        identifications.add(BirdIdentification.fromLabel(label, entry.value));

        if (identifications.length >= 10) {
          break;
        }
      }

      return identifications;
    } finally {
      // Always release native TensorFlow resources.
      interpreter?.close();
    }
  }
}
