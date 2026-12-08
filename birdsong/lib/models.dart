import 'models/bird_identification.dart';

class Recording {
  final String id;
  final String filePath;
  final String? audioUrl;
  final DateTime recordedAt;
  final int durationSeconds;

  final List<BirdIdentification> identifications;

  const Recording({
    required this.id,
    required this.filePath,
    this.audioUrl,
    required this.recordedAt,
    required this.durationSeconds,
    this.identifications = const [],
  });

  // Highest-confidence identification.
  BirdIdentification? get topIdentification {
    if (identifications.isEmpty) return null;

    return identifications.reduce((a, b) => a.score >= b.score ? a : b);
  }

  // Create an updated recording.
  Recording copyWith({String? audioUrl}) {
    return Recording(
      id: id,
      filePath: filePath,
      audioUrl: audioUrl ?? this.audioUrl,
      recordedAt: recordedAt,
      durationSeconds: durationSeconds,
      identifications: identifications,
    );
  }

  factory Recording.fromJson(Map<String, dynamic> json) {
    return Recording(
      id: json['id'] as String,
      filePath: json['filePath'] as String,
      audioUrl: json['audioUrl'] as String?,
      recordedAt: DateTime.parse(json['recordedAt'] as String),
      durationSeconds: json['durationSeconds'] as int,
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
      'audioUrl': audioUrl,
      'recordedAt': recordedAt.toIso8601String(),
      'durationSeconds': durationSeconds,
      'identifications': identifications.map((e) => e.toJson()).toList(),
    };
  }
}
