import 'dart:io';

import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';

class AudioService {
  final AudioRecorder _recorder = AudioRecorder();

  String? _currentPath;

  Future<bool> get isRecording => _recorder.isRecording();

  // Start recording
  Future<void> startRecording() async {
    final hasPermission = await _recorder.hasPermission();

    if (!hasPermission) {
      throw Exception('Microphone permission denied.');
    }

    final directory = await getApplicationDocumentsDirectory();

    final audioDirectory = Directory('${directory.path}/recordings');

    if (!await audioDirectory.exists()) {
      await audioDirectory.create(recursive: true);
    }

    final id = DateTime.now().microsecondsSinceEpoch.toString();

    _currentPath = '${audioDirectory.path}/$id.wav';

    await _recorder.start(
      const RecordConfig(
        encoder: AudioEncoder.wav,
        sampleRate: 48000,
        numChannels: 1,
      ),
      path: _currentPath!,
    );
  }

  // Stop recording
  Future<String?> stopRecording() async {
    final path = await _recorder.stop();

    _currentPath = null;

    return path;
  }

  // Delete audio file
  Future<void> deleteRecording(String path) async {
    final file = File(path);

    if (await file.exists()) {
      await file.delete();
    }
  }

  Future<void> dispose() async {
    await _recorder.dispose();
  }
}
