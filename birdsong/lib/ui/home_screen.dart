import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../viewmodels/recording_vm.dart';
import 'recording_tile.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  RecordingVm? _vm;

  @override
  void initState() {
    super.initState();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    Future.microtask(() {
      if (!mounted) return;
      context.read<RecordingVm>().init();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final newVm = context.read<RecordingVm>();

    if (_vm != newVm) {
      _vm?.removeListener(_updatePulse);

      _vm = newVm;
      _vm!.addListener(_updatePulse);

      _updatePulse();
    }
  }

  // Animate microphone when recording
  void _updatePulse() {
    if (_vm?.isRecording == true) {
      if (!_pulseController.isAnimating) {
        _pulseController.repeat(reverse: true);
      }
    } else {
      _pulseController.stop();
      _pulseController.value = 0;
    }
  }

  @override
  void dispose() {
    _vm?.removeListener(_updatePulse);
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<RecordingVm>();

    return Scaffold(
      backgroundColor: Colors.grey.shade100,

      appBar: AppBar(
        title: const Text(
          'BirdSong',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF397653),
        foregroundColor: Colors.white,
      ),

      body: Stack(
        children: [
          // Main recording list
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 18, 16, 10),
                child: Text(
                  'Your Recordings',
                  style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
                ),
              ),

              // Recording status
              if (vm.isRecording)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.circle, color: Colors.red, size: 10),
                      const SizedBox(width: 8),
                      Text(
                        'Recording ${vm.formattedDuration}',
                        style: const TextStyle(
                          color: Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),

              // Error message
              if (vm.error != null)
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    vm.error!,
                    style: const TextStyle(color: Colors.red),
                  ),
                ),

              Expanded(
                child: vm.busy
                    ? const Center(child: CircularProgressIndicator())
                    : vm.recordings.isEmpty
                    ? const Center(
                        child: Text(
                          'No recordings yet.\n'
                          'Press the microphone to record your first birdsong!',
                          textAlign: TextAlign.center,
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.only(bottom: 120),
                        itemCount: vm.recordings.length,
                        itemBuilder: (context, index) {
                          final recording = vm.recordings[index];

                          return RecordingTile(
                            key: ValueKey(recording.id),
                            recording: recording,
                            onDelete: () {
                              vm.removeRecording(recording);
                            },
                          );
                        },
                      ),
              ),
            ],
          ),

          // Floating microphone button
          Positioned(
            bottom: 20,
            left: 0,
            right: 0,
            child: Center(
              child: AnimatedBuilder(
                animation: _pulseController,
                builder: (context, child) {
                  final scale = vm.isRecording
                      ? 1.0 + (_pulseController.value * 0.12)
                      : 1.0;

                  return Transform.scale(scale: scale, child: child);
                },
                child: FloatingActionButton(
                  heroTag: 'recordButton',
                  elevation: 6,
                  backgroundColor: vm.isRecording ? Colors.red : Colors.black,
                  foregroundColor: Colors.white,
                  shape: const CircleBorder(),
                  onPressed: vm.busy
                      ? null
                      : () {
                          if (vm.isRecording) {
                            vm.stopRecording();
                          } else {
                            vm.startRecording();
                          }
                        },
                  child: Icon(
                    vm.isRecording ? Icons.stop : Icons.mic,
                    size: 30,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
