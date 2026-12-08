class BirdIdentification {
  final String scientificName;
  final String commonName;
  final double score;

  const BirdIdentification({
    required this.scientificName,
    required this.commonName,
    required this.score,
  });

  // Display score as a percentage.
  String get confidencePercentage => '${(score * 100).toStringAsFixed(1)}%';

  // Parse one line from BirdNET's label.txt.
  factory BirdIdentification.fromLabel(String label, double score) {
    final separator = label.indexOf('_');

    if (separator == -1) {
      return BirdIdentification(
        scientificName: label.trim(),
        commonName: label.trim(),
        score: score,
      );
    }

    return BirdIdentification(
      scientificName: label.substring(0, separator).trim(),
      commonName: label.substring(separator + 1).trim(),
      score: score,
    );
  }

  factory BirdIdentification.fromJson(Map<String, dynamic> json) {
    return BirdIdentification(
      scientificName: json['scientificName'] as String,
      commonName: json['commonName'] as String,
      score: (json['score'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'scientificName': scientificName,
      'commonName': commonName,
      'score': score,
    };
  }
}
