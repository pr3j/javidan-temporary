/// A person who has supported the project, shown in the Supporters
/// screen. Deliberately carries no donation amount: the archive treats
/// every supporter the same regardless of how much they gave — the list
/// is recognition, not a leaderboard.
class Supporter {
  const Supporter({
    required this.id,
    required this.name,
    this.note,
    required this.joinedAt,
  });

  final String id;
  final String name;

  /// An optional short message from the supporter, shown alongside their
  /// name — not a comment thread, just a line they chose to attach.
  final String? note;

  /// When they were added to the list. Used for "most recent" ordering,
  /// not displayed as an exact date in the UI.
  final DateTime joinedAt;

  factory Supporter.fromJson(Map<String, dynamic> json) => Supporter(
        id: json['id'] as String,
        name: json['name'] as String? ?? '',
        note: json['note'] as String?,
        joinedAt: DateTime.tryParse(json['joinedAt'] as String? ?? '') ?? DateTime.fromMillisecondsSinceEpoch(0),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        if (note != null) 'note': note,
        'joinedAt': joinedAt.toIso8601String(),
      };
}
