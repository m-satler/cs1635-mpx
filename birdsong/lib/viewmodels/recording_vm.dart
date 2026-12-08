import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models.dart';
import '../models/bird_identification.dart';

import '../services/audio_service.dart';
import '../services/birdnet_service.dart';
import '../services/bird_label_service.dart';
import '../services/wav_audio_reader.dart';

import '../storage/local_store.dart';

class RecordingVm extends ChangeNotifier {
  final AudioService _audio;
  final LocalStore _store;
  final BirdNetService _birdNet;
  final BirdLabelService _labels;

  RecordingVm(this._audio, this._store, this._birdNet, this._labels);

  bool _busy = true;
  bool get busy => _busy;

  bool _isRecording = false;
  bool get isRecording => _isRecording;

  String? _error;
  String? get error => _error;

  int _durationSeconds = 0;
  int get durationSeconds => _durationSeconds;

  List<Recording> _recordings = [];

  List<Recording> get recordings => List.unmodifiable(_recordings);

  Timer? _timer;
  final Stopwatch _stopwatch = Stopwatch();

  String get formattedDuration {
    final minutes = _durationSeconds ~/ 60;
    final seconds = _durationSeconds % 60;

    return '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}';
  }

  // Load recordings.
  Future<void> init() async {
    _busy = true;
    _error = null;
    notifyListeners();

    try {
      _recordings = await _store.readRecordings();

      _recordings.sort((a, b) => b.recordedAt.compareTo(a.recordedAt));
    } catch (e) {
      _error = 'Could not load recordings: $e';
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  // Start recording.
  Future<void> startRecording() async {
    if (_isRecording || _busy) return;

    _error = null;
    _durationSeconds = 0;

    notifyListeners();

    try {
      await _audio.startRecording();

      _stopwatch.reset();
      _stopwatch.start();

      _isRecording = true;

      _timer = Timer.periodic(const Duration(milliseconds: 250), (_) {
        _durationSeconds = _stopwatch.elapsed.inSeconds;
        notifyListeners();
      });

      notifyListeners();
    } catch (e) {
      _stopwatch.stop();

      _error = 'Could not start recording: $e';

      notifyListeners();
    }
  }

  // Stop recording, identify birds, and save to Firebase.
  Future<void> stopRecording() async {
    if (!_isRecording) return;

    _timer?.cancel();
    _timer = null;

    _stopwatch.stop();

    _durationSeconds = _stopwatch.elapsed.inSeconds;

    try {
      // Stop recording.
      final path = await _audio.stopRecording();

      if (path == null) {
        throw Exception('Audio file was not saved.');
      }

      final recordingId = DateTime.now().microsecondsSinceEpoch.toString();

      final recordedAt = DateTime.now();

      final duration = _durationSeconds;

      _isRecording = false;
      _durationSeconds = 0;

      _stopwatch.reset();

      notifyListeners();

      // Run BirdNET identification.
      List<BirdIdentification> identifications = [];

      try {
        if (!_birdNet.isLoaded) {
          throw StateError('BirdNET model is not loaded.');
        }

        final audioSamples = await WavAudioReader.readAudio(path);

        debugPrint('Starting BirdNET identification...');

        identifications = await _birdNet.identifyAudio(
          audio: audioSamples,
          labels: _labels.labels,
          recordedAt: recordedAt,
          minConfidence: 0.1,
        );

        debugPrint('BirdNET found ${identifications.length} species.');
      } catch (e) {
        debugPrint('BirdNET identification failed: $e');

        _error = 'Recording saved, but bird identification failed: $e';
      }

      // Create recording.
      final recording = Recording(
        id: recordingId,
        filePath: path,
        recordedAt: recordedAt,
        durationSeconds: duration,
        identifications: identifications,
      );

      Recording savedRecording = recording;

      // Upload to Firebase.
      try {
        savedRecording = await _store.saveRecording(recording);

        debugPrint('Firebase upload successful.');
      } catch (e) {
        debugPrint('Firebase upload failed: $e');

        _error = 'Recording saved locally, but Firebase upload failed: $e';
      }

      // Add recording to the list.
      _recordings.insert(0, savedRecording);

      // Update local backup.
      try {
        await _store.writeRecordings(_recordings);
      } catch (e) {
        debugPrint('Local backup failed: $e');
      }

      debugPrint('Recording saved successfully.');
    } catch (e) {
      _error = 'Could not save recording: $e';

      _isRecording = false;
      _durationSeconds = 0;

      _stopwatch.reset();
    } finally {
      notifyListeners();
    }
  }

  // Delete recording from device and Firebase.
  Future<void> removeRecording(Recording recording) async {
    try {
      // Delete cloud copy.
      await _store.deleteRecording(recording);

      // Delete local audio.
      await _audio.deleteRecording(recording.filePath);

      // Remove from list.
      _recordings.removeWhere((r) => r.id == recording.id);

      // Update local backup.
      await _store.writeRecordings(_recordings);

      _error = null;
    } catch (e) {
      _error = 'Could not delete recording: $e';
    }

    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();

    _stopwatch.stop();

    _audio.dispose();

    _birdNet.dispose();

    super.dispose();
  }
}
