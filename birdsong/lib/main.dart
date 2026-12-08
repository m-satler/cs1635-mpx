import 'package:flutter/material.dart';

import 'app.dart';
import 'services/birdnet_service.dart';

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

  runApp(const MyApp());
}
