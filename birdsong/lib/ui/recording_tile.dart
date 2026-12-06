import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:intl/intl.dart';

import '../models.dart';

class RecordingTile extends StatefulWidget {
  final Recording recording;
  final VoidCallback onDelete;

  const RecordingTile({
    super.key,
    required this.recording,
    required this.onDelete,
  });

  @override
  State<RecordingTile> createState() => _RecordingTileState();
}

class _RecordingTileState extends State<RecordingTile> {
  final AudioPlayer _player = AudioPlayer();

  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();

    _player.playerStateStream.listen((state) async {
      if (!mounted) return;

      if (state.processingState == ProcessingState.completed) {
        await _player.pause();
        await _player.seek(Duration.zero);

        if (mounted) {
          setState(() {});
        }
      }
    });

    _loadAudio();
  }

  Future<void> _loadAudio() async {
    try {
      await _player.setFilePath(widget.recording.filePath);
    } catch (e) {
      _error = 'Audio unavailable';
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  String get _timestamp {
    return DateFormat('MMM d, yyyy · h:mm a')
        .format(widget.recording.recordedAt);
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final identification = widget.recording.topIdentification;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            // Bird image placeholder
            const CircleAvatar(
              radius: 30,
              backgroundColor: Color(0xFFE4EDE2),
              child: Icon(
                Icons.flutter_dash,
                size: 36,
                color: Color(0xFF397653),
              ),
            ),

            const SizedBox(width: 12),

            // Recording information and audio controls
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Placeholder bird identification
                  Text(
                    identification?.commonName ?? 'Identifying...',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),

                  const SizedBox(height: 2),

                  Text(
                    identification == null
                        ? 'Awaiting identification'
                        : '${(identification.score * 100).toStringAsFixed(0)}% Confidence',
                    style: const TextStyle(
                      color: Color(0xFF397653),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 6),

                  // Audio playback controls
                  if (_loading)
                    const LinearProgressIndicator()
                  else if (_error != null)
                    Text(
                      _error!,
                      style: const TextStyle(color: Colors.red, fontSize: 11),
                    )
                  else
                    Row(
                      children: [
                        StreamBuilder<PlayerState>(
                          stream: _player.playerStateStream,
                          builder: (context, snapshot) {
                            final playing = snapshot.data?.playing ?? false;

                            return IconButton(
                              constraints: const BoxConstraints(),
                              padding: EdgeInsets.zero,
                              visualDensity: VisualDensity.compact,
                              iconSize: 27,
                              color: const Color(0xFF397653),
                              icon: Icon(
                                playing
                                    ? Icons.pause_circle
                                    : Icons.play_circle,
                              ),
                              onPressed: () async {
                                if (playing) {
                                  await _player.pause();
                                } else {
                                  await _player.play();
                                }
                              },
                            );
                          },
                        ),

                        const SizedBox(width: 6),

                        Expanded(
                          child: StreamBuilder<Duration?>(
                            stream: _player.durationStream,
                            builder: (context, durationSnapshot) {
                              final duration =
                                  durationSnapshot.data ?? Duration.zero;

                              return StreamBuilder<Duration>(
                                stream: _player.positionStream,
                                builder: (context, positionSnapshot) {
                                  final position =
                                      positionSnapshot.data ?? Duration.zero;

                                  final max = duration.inMilliseconds
                                      .toDouble();

                                  final progress = max > 0
                                      ? (position.inMilliseconds / max).clamp(
                                          0.0,
                                          1.0,
                                        )
                                      : 0.0;

                                  return Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      LinearProgressIndicator(
                                        value: progress,
                                        backgroundColor: Colors.grey.shade300,
                                        color: const Color(0xFF397653),
                                        minHeight: 4,
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        '${position.inSeconds}s / '
                                        '${duration.inSeconds}s',
                                        style: const TextStyle(
                                          fontSize: 10,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              );
                            },
                          ),
                        ),
                      ],
                    ),

                  const SizedBox(height: 5),

                  // Recording timestamp
                  Text(
                    _timestamp,
                    style: TextStyle(fontSize: 10, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 4),

            // Delete button
            IconButton(
              tooltip: 'Delete recording',
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              onPressed: () async {
                await _player.stop();

                if (mounted) {
                  widget.onDelete();
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
