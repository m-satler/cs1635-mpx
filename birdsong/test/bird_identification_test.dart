import 'package:flutter_test/flutter_test.dart';
import 'package:birdsong/models/bird_identification.dart';

void main() {
  group('BirdIdentification', () {
    test('confidencePercentage formats correctly', () {
      const bird = BirdIdentification(
        scientificName: 'Corvus brachyrhynchos',
        commonName: 'American Crow',
        score: 0.923,
      );

      expect(bird.confidencePercentage, '92.3%');
    });

    test('fromJson parses correctly', () {
      final bird = BirdIdentification.fromJson({
        'scientificName': 'Corvus brachyrhynchos',
        'commonName': 'American Crow',
        'score': 0.8,
      });

      expect(bird.scientificName, 'Corvus brachyrhynchos');

      expect(bird.commonName, 'American Crow');

      expect(bird.score, 0.8);
    });
  });
}
