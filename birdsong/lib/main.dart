import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

import 'app.dart';
import 'firebase_options.dart';

import 'services/bird_label_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase.
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // Load BirdNET labels.
  final labelService = BirdLabelService();

  try {
    await labelService.loadLabels();
  } catch (e) {
    debugPrint('Bird labels loading failed: $e');
  }

  runApp(MyApp(labels: labelService));
}
