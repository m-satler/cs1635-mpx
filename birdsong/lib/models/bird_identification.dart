
class BirdIdentification {
  final String commonName;
  final String scientificName;
  final double confidence;
  final double startTimeSeconds;
  final double endTimeSeconds;

  const BirdIdentification({
    required this.commonName,
    required this.scientificName,
    required this.confidence,
    required this.startTimeSeconds,
    required this.endTimeSeconds,
  });

  Map<String, dynamic> toJson() {
    return {
      'commonName': commonName,
      'scientificName': scientificName,
      'confidence': confidence,
      'startTimeSeconds': startTimeSeconds,
      'endTimeSeconds': endTimeSeconds,
    };
  }

  factory BirdIdentification.fromJson(
    Map<String, dynamic> json,
  ) {
    return BirdIdentification(
      commonName: json['commonName'] as String,
      scientificName: json['scientificName'] as String,
      confidence: (json['confidence'] as num).toDouble(),
      startTimeSeconds:
          (json['startTimeSeconds'] as num).toDouble(),
      endTimeSeconds:
          (json['endTimeSeconds'] as num).toDouble(),
    );
  }
}
