import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:birdsong/models/bird_identification.dart';
import 'package:birdsong/models.dart';
import 'package:birdsong/ui/recording_tile.dart';

void main() {
  group('Widget Tests', () {
    testWidgets('RecordingTile displays bird name', (
      WidgetTester tester,
    ) async {
      final recording = Recording(
        id: '1',
        filePath: '',
        recordedAt: DateTime.now(),
        durationSeconds: 5,
        identifications: const [
          BirdIdentification(
            scientificName: 'Corvus brachyrhynchos',
            commonName: 'American Crow',
            score: 0.90,
          ),
        ],
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: RecordingTile(recording: recording, onDelete: () {}),
          ),
        ),
      );

      await tester.pump();

      expect(find.text('American Crow'), findsOneWidget);
    });

    testWidgets('RecordingTile displays confidence percentage', (
      WidgetTester tester,
    ) async {
      final recording = Recording(
        id: '1',
        filePath: '',
        recordedAt: DateTime.now(),
        durationSeconds: 5,
        identifications: const [
          BirdIdentification(
            scientificName: 'Corvus brachyrhynchos',
            commonName: 'American Crow',
            score: 0.90,
          ),
        ],
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: RecordingTile(recording: recording, onDelete: () {}),
          ),
        ),
      );

      await tester.pump();

      expect(find.text('90% Confidence'), findsOneWidget);
    });

    testWidgets('Delete button calls callback', (WidgetTester tester) async {
      bool wasDeleted = false;

      final recording = Recording(
        id: '1',
        filePath: '',
        recordedAt: DateTime.now(),
        durationSeconds: 5,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: RecordingTile(
              recording: recording,
              onDelete: () {
                wasDeleted = true;
              },
            ),
          ),
        ),
      );

      await tester.tap(find.byIcon(Icons.delete_outline));

      await tester.pump();

      expect(wasDeleted, isTrue);
    });
  });

  group('ViewModel Style Test', () {
    test('Recording returns highest confidence identification', () {
      final recording = Recording(
        id: '1',
        filePath: 'audio.wav',
        recordedAt: DateTime.now(),
        durationSeconds: 5,
        identifications: const [
          BirdIdentification(
            scientificName: 'Bird A',
            commonName: 'Bird A',
            score: 0.45,
          ),
          BirdIdentification(
            scientificName: 'Bird B',
            commonName: 'Bird B',
            score: 0.91,
          ),
        ],
      );

      expect(recording.topIdentification?.commonName, 'Bird B');
    });
  });
}
