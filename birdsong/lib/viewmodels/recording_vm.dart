import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models.dart';
import '../services/audio_service.dart';
import '../storage/local_store.dart';

class RecordingVm extends ChangeNotifier {
  final AudioService _audio;
  final LocalStore _store;

  RecordingVm(this._audio, this._store);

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

  String get formattedDuration {
    final minutes = _durationSeconds ~/ 60;
    final seconds = _durationSeconds % 60;

    return '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}';
  }

  // Load existing recordings
  Future<void> init() async {
    _busy = true;
    _error = null;
    notifyListeners();

    try {
      _recordings = await _store.readRecordings();
    } catch (e) {
      _error = 'Could not load recordings: $e';
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  // Start a new recording
  Future<void> startRecording() async {
    if (_isRecording || _busy) return;

    _error = null;
    _durationSeconds = 0;

    try {
      await _audio.startRecording();

      _isRecording = true;

      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        _durationSeconds++;
        notifyListeners();
      });

      notifyListeners();
    } catch (e) {
      _error = 'Could not start recording: $e';
      notifyListeners();
    }
  }

  // Stop recording and save metadata
  Future<void> stopRecording() async {
    if (!_isRecording) return;

    _timer?.cancel();
    _timer = null;

    try {
      final path = await _audio.stopRecording();

      if (path == null) {
        throw Exception('Audio file was not saved.');
      }

      final recording = Recording(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        filePath: path,
        recordedAt: DateTime.now(),
        durationSeconds: _durationSeconds,
      );

      _recordings.insert(0, recording);

      await _store.writeRecordings(_recordings);

      _isRecording = false;
      _durationSeconds = 0;
    } catch (e) {
      _error = 'Could not save recording: $e';
      _isRecording = false;
      _durationSeconds = 0;
    } finally {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _audio.dispose();
    super.dispose();
  }
}
