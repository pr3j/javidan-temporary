import '../../core/utils/localized_text.dart';

/// One reading unit of the Shahnameh (§12, §13). The `order` field defines
/// reading sequence; `estimatedMinutes` drives the "Today's reading — 6
/// minutes" microcopy.
class ShahnamehSection {
  const ShahnamehSection({
    required this.id,
    required this.title,
    required this.order,
    this.chapter,
    this.body,
    this.estimatedMinutes = 5,
    this.sourceIds = const [],
  });

  final String id;
  final LocalizedText title;
  final int order;
  final LocalizedText? chapter;
  final LocalizedText? body;
  final int estimatedMinutes;
  final List<String> sourceIds;

  factory ShahnamehSection.fromJson(Map<String, dynamic> json) => ShahnamehSection(
        id: json['id'] as String,
        title: LocalizedTextX.fromJson(json['title']) ?? {'en': json['id'] as String},
        order: json['order'] as int? ?? 0,
        chapter: LocalizedTextX.fromJson(json['chapter']),
        body: LocalizedTextX.fromJson(json['body']),
        estimatedMinutes: json['estimatedMinutes'] as int? ?? 5,
        sourceIds: (json['sourceIds'] as List<dynamic>? ?? []).map((e) => e.toString()).toList(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'order': order,
        if (chapter != null) 'chapter': chapter,
        if (body != null) 'body': body,
        'estimatedMinutes': estimatedMinutes,
        'sourceIds': sourceIds,
      };
}
