import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/birdnet_service.dart';
import '../services/bird_label_service.dart';
import 'services/audio_service.dart';
import 'storage/local_store.dart';
import 'viewmodels/recording_vm.dart';
import 'ui/home_screen.dart';

class MyApp extends StatelessWidget {
  final BirdNetService birdNet;
  final BirdLabelService labels;

  const MyApp({super.key, required this.birdNet, required this.labels});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => RecordingVm(AudioService(), LocalStore(), birdNet, labels),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'BirdSong',
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF397653)),
          appBarTheme: const AppBarTheme(
            backgroundColor: Color(0xFF397653),
            foregroundColor: Colors.white,
          ),
        ),
        home: const HomeScreen(),
      ),
    );
  }
}
