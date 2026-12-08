import 'package:flutter/material.dart';

import 'app.dart';
import 'services/birdnet_service.dart';
import 'services/bird_label_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  debugPrint('========== BIRDSONG STARTING ==========');

  final birdNet = BirdNetService();

  try {
    debugPrint('Attempting to load BirdNET...');

    await birdNet.loadModel();

    debugPrint('========== BIRDNET LOADED ==========');
  } catch (e, stackTrace) {
    debugPrint('========== BIRDNET ERROR ==========');
    debugPrint('$e');
    debugPrint('$stackTrace');
  }

  final labelService = BirdLabelService();

  try {
    await labelService.loadLabels();

    debugPrint('Bird labels loaded: ${labelService.labels.length}');
    debugPrint('First label: ${labelService.labels.first}');
    debugPrint('Last label: ${labelService.labels.last}');
  } catch (e) {
    debugPrint('Label loading failed: $e');
  }

  runApp(MyApp(birdNet: birdNet, labels: labelService));
}
