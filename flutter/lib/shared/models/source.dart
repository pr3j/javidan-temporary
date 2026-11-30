import '../../core/utils/localized_text.dart';

/// A citation for a claim in the archive (§11).
class Source {
  const Source({
    required this.id,
    required this.title,
    this.author,
    this.publication,
    this.url,
    this.date,
    this.notes,
  });

  final String id;
  final LocalizedText title;
  final String? author;
  final String? publication;
  final String? url;
  final String? date;
  final LocalizedText? notes;

  factory Source.fromJson(Map<String, dynamic> json) => Source(
        id: json['id'] as String,
        title: LocalizedTextX.fromJson(json['title']) ?? {'en': json['id'] as String},
        author: json['author'] as String?,
        publication: json['publication'] as String?,
        url: json['url'] as String?,
        date: json['date'] as String?,
        notes: LocalizedTextX.fromJson(json['notes']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        if (author != null) 'author': author,
        if (publication != null) 'publication': publication,
        if (url != null) 'url': url,
        if (date != null) 'date': date,
        if (notes != null) 'notes': notes,
      };
}
