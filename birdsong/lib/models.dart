class Recording {
  final String id;
  final String filePath;
  final DateTime recordedAt;
  final int durationSeconds;

  const Recording({
    required this.id,
    required this.filePath,
    required this.recordedAt,
    required this.durationSeconds,
  });

  factory Recording.fromJson(Map<String, dynamic> json) {
    return Recording(
      id: json['id'],
      filePath: json['filePath'],
      recordedAt: DateTime.parse(json['recordedAt']),
      durationSeconds: json['durationSeconds'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'filePath': filePath,
      'recordedAt': recordedAt.toIso8601String(),
      'durationSeconds': durationSeconds,
    };
  }
}
