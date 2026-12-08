import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

import 'app.dart';
import 'firebase_options.dart';

import 'services/birdnet_service.dart';
import 'services/bird_label_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase.
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  debugPrint('========== BIRDSONG STARTING ==========');

  // Load BirdNET.
  final birdNet = BirdNetService();

  try {
    await birdNet.loadModel();
    debugPrint('========== BIRDNET LOADED ==========');
  } catch (e) {
    debugPrint('BirdNET loading failed: $e');
  }

  // Load BirdNET labels.
  final labelService = BirdLabelService();

  try {
    await labelService.loadLabels();
    debugPrint('Loaded ${labelService.labels.length} bird labels.');
  } catch (e) {
    debugPrint('Bird labels loading failed: $e');
  }

  runApp(MyApp(birdNet: birdNet, labels: labelService));
}
