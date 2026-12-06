import 'dart:async';
import 'dart:isolate';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../models.dart';
import '../models/bird_identification.dart';

import '../services/birdnet_worker.dart';
import '../services/audio_service.dart';
import '../services/bird_label_service.dart';
import '../storage/local_store.dart';

class RecordingVm extends ChangeNotifier {
  final AudioService _audio;
  final LocalStore _store;
  final BirdLabelService _labels;

  RecordingVm(this._audio, this._store, this._labels);

  bool _busy = true;
  bool get busy => _busy;

  bool _isRecording = false;
  bool get isRecording => _isRecording;

  bool _isIdentifying = false;
  bool get isIdentifying => _isIdentifying;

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

  // Load existing recordings.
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
    if (_isRecording || _isIdentifying || _busy) return;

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

  // Stop recording, identify birds, and save.
  Future<void> stopRecording() async {
    if (!_isRecording || _isIdentifying) return;

    _timer?.cancel();
    _timer = null;

    _stopwatch.stop();

    _durationSeconds = _stopwatch.elapsed.inSeconds;

    final duration = _durationSeconds;

    try {
      final path = await _audio.stopRecording();
      if (path == null) {
        throw Exception('Audio file was not saved.');
      }

      final recordingId = DateTime.now().microsecondsSinceEpoch.toString();

      final recordedAt = DateTime.now();

      _isRecording = false;
      _isIdentifying = true;

      _durationSeconds = 0;
      _stopwatch.reset();

      _error = null;

      notifyListeners();

      List<BirdIdentification> identifications = [];

      // Run BirdNET identification.
      try {
        final modelData = await rootBundle.load('assets/models/birdnet.tflite');

        final modelBytes = Uint8List.fromList(
          modelData.buffer.asUint8List(
            modelData.offsetInBytes,
            modelData.lengthInBytes,
          ),
        );

        final workerFilePath = path;
        final workerLabels = List<String>.from(_labels.labels);

        identifications = await Isolate.run(
          () => BirdNetWorker.identify(
            filePath: workerFilePath,
            modelBytes: modelBytes,
            labels: workerLabels,
            minConfidence: 0.1,
          ),
        );
      } catch (e) {
        _error = 'Recording saved, but bird identification failed: $e';
      }

      // Create recording with identification results.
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
      } catch (e) {
        _error = 'Recording saved locally, but Firebase upload failed: $e';
      }

      // Update recordings list.
      _recordings.insert(0, savedRecording);

      // Update local backup.
      try {
        await _store.writeRecordings(_recordings);
      } catch (e) {
        debugPrint('Local backup failed: $e');
      }
    } catch (e) {
      _error = 'Could not save recording: $e';

      _isRecording = false;
      _durationSeconds = 0;

      _stopwatch.reset();
    } finally {
      _isRecording = false;
      _isIdentifying = false;

      notifyListeners();
    }
  }

  // Delete recording from device and Firebase.
  Future<void> removeRecording(Recording recording) async {
    try {
      await _store.deleteRecording(recording);

      await _audio.deleteRecording(recording.filePath);

      _recordings.removeWhere((r) => r.id == recording.id);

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

    super.dispose();
  }
}
