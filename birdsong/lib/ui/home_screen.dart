import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../viewmodels/recording_vm.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();

    Future.microtask(() {
      if (!mounted) return;

      context.read<RecordingVm>().init();
    });
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<RecordingVm>();

    Widget body;

    if (vm.busy) {
      body = const Center(child: CircularProgressIndicator());
    } else {
      body = Column(
        children: [
          // Recording controls
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const Icon(
                  Icons.music_note,
                  size: 60,
                  color: Color(0xFF397653),
                ),

                const SizedBox(height: 12),

                const Text(
                  'BirdSong Recorder',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 20),

                Text(
                  vm.formattedDuration,
                  style: const TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 16),

                if (vm.isRecording)
                  const Text(
                    'Recording...',
                    style: TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  )
                else
                  const Text('Ready to record'),

                const SizedBox(height: 20),

                if (!vm.isRecording)
                  ElevatedButton.icon(
                    onPressed: () {
                      vm.startRecording();
                    },
                    icon: const Icon(Icons.mic),
                    label: const Text('Start Recording'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF397653),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 16,
                      ),
                    ),
                  )
                else
                  ElevatedButton.icon(
                    onPressed: () {
                      vm.stopRecording();
                    },
                    icon: const Icon(Icons.stop),
                    label: const Text('Stop Recording'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 16,
                      ),
                    ),
                  ),
              ],
            ),
          ),

          const Divider(),

          // Error state
          if (vm.error != null)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(vm.error!, style: const TextStyle(color: Colors.red)),
            ),

          // Recording history
          const Padding(
            padding: EdgeInsets.all(16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'My Recordings',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
          ),

          Expanded(
            child: vm.recordings.isEmpty
                ? const Center(
                    child: Text(
                      'No recordings yet.\nRecord your first birdsong!',
                      textAlign: TextAlign.center,
                    ),
                  )
                : ListView.builder(
                    itemCount: vm.recordings.length,
                    itemBuilder: (context, index) {
                      final recording = vm.recordings[index];

                      return ListTile(
                        leading: const CircleAvatar(
                          backgroundColor: Color(0xFF397653),
                          child: Icon(Icons.audiotrack, color: Colors.white),
                        ),
                        title: Text('Recording ${index + 1}'),
                        subtitle: Text(
                          '${DateFormat.yMMMd().add_jm().format(recording.recordedAt)}\n'
                          'Duration: ${recording.durationSeconds}s',
                        ),
                        isThreeLine: true,
                        trailing: const Icon(Icons.chevron_right),
                      );
                    },
                  ),
          ),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('BirdSong'), centerTitle: true),
      body: body,
    );
  }
}
