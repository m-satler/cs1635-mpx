import 'package:flutter/foundation.dart';
import 'package:tflite_flutter/tflite_flutter.dart';

class BirdNetService {
  Interpreter? _interpreter;

  bool get isLoaded => _interpreter != null;

  Future<void> loadModel() async {
    try {
      debugPrint('Loading BirdNET model...');

      _interpreter = await Interpreter.fromAsset(
        'assets/models/birdnet.tflite',
      );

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

  void dispose() {
    _interpreter?.close();
    _interpreter = null;
  }
}
