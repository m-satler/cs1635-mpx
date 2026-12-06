import 'package:flutter_test/flutter_test.dart';

import 'package:birdsong/models.dart';
import 'package:birdsong/models/bird_identification.dart';

void main() {
  group('Recording', () {
    test('topIdentification returns highest scoring bird', () {
      final recording = Recording(
        id: '1',
        filePath: 'test.wav',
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
            score: 0.92,
          ),
        ],
      );

      expect(recording.topIdentification?.commonName, 'Bird B');
    });

    test('copyWith updates audioUrl', () {
      final recording = Recording(
        id: '1',
        filePath: 'test.wav',
        recordedAt: DateTime.now(),
        durationSeconds: 5,
      );

      final updated = recording.copyWith(
        audioUrl: 'https://firebase.com/audio.wav',
      );

      expect(updated.audioUrl, 'https://firebase.com/audio.wav');
    });
  });
}
