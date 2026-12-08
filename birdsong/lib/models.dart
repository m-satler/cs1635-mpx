import 'models/bird_identification.dart';

class Recording {
  final String id;
  final String filePath;
  final DateTime recordedAt;
  final int durationSeconds;

  // BirdNET identification results
  final List<BirdIdentification> identifications;

  const Recording({
    required this.id,
    required this.filePath,
    required this.recordedAt,
    required this.durationSeconds,
    this.identifications = const [],
  });

  // Convenience getter for the highest-confidence identification
  BirdIdentification? get topIdentification {
    if (identifications.isEmpty) return null;

    return identifications.reduce(
      (a, b) => a.confidence >= b.confidence ? a : b,
    );
  }

  factory Recording.fromJson(Map<String, dynamic> json) {
    return Recording(
      id: json['id'] as String,
      filePath: json['filePath'] as String,
      recordedAt: DateTime.parse(json['recordedAt'] as String),
      durationSeconds: json['durationSeconds'] as int,

      // Old recordings won't have this field.
      identifications:
          (json['identifications'] as List<dynamic>?)
              ?.map(
                (e) => BirdIdentification.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'filePath': filePath,
      'recordedAt': recordedAt.toIso8601String(),
      'durationSeconds': durationSeconds,
      'identifications': identifications.map((e) => e.toJson()).toList(),
    };
  }
}
