/// One entry under a person's "یادگار" (legacy/remembrance) section —
/// a photograph, an excerpt of their writing, a recorded memory, etc.
class LegacyItem {
  const LegacyItem({required this.type, required this.title, this.mediaUrl, this.caption});

  /// e.g. 'photo', 'text', 'audio'.
  final String type;
  final String title;
  final String? mediaUrl;
  final String? caption;

  factory LegacyItem.fromJson(Map<String, dynamic> json) => LegacyItem(
        type: json['type'] as String? ?? 'text',
        title: json['title'] as String? ?? '',
        mediaUrl: json['mediaUrl'] as String?,
        caption: json['caption'] as String?,
      );
}
