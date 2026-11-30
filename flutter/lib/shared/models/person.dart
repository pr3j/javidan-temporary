import '../../core/utils/localized_text.dart';
import 'evidence.dart';
import 'legacy_item.dart';

/// A person in the memory archive (§10).
///
/// Deliberately permissive: not every record has every field, and the UI
/// (person_detail_screen.dart) must render gracefully when fields are
/// missing rather than assume a fixed shape.
class Person {
  const Person({
    required this.id,
    required this.name,
    this.portraitUrl,
    this.thumbnailUrl,
    this.dayOfYear,
    this.yearDisplay,
    this.shortDescription,
    this.biography,
    this.legacy = const [],
    this.about,
    this.evidenceStatus = EvidenceStatus.unknown,
    this.sourceIds = const [],
  });

  final String id;
  final LocalizedText name;
  final String? portraitUrl;

  /// A smaller, pre-sized image for list/grid contexts (avatars, list
  /// rows), separate from [portraitUrl]'s full-resolution detail-page
  /// image. Optional: content records are not required to provide one.
  /// When absent, list contexts fall back to [portraitUrl] decoded at a
  /// constrained size (see `memCacheWidth`/`memCacheHeight` usage in
  /// PersonListScreen) rather than requiring every record to be
  /// re-authored before this can be used.
  final String? thumbnailUrl;

  /// Gregorian day-of-year used to place this person in the daily rotation.
  /// Optional — many archive records will not be tied to a specific day.
  final int? dayOfYear;

  /// Free-form, localized display string for dates ("935–1020" or similar).
  /// Kept as display text rather than a structured date because year/era
  /// representation depends on the calendar-system research document.
  final LocalizedText? yearDisplay;

  final LocalizedText? shortDescription;
  final LocalizedText? biography;
  final List<LegacyItem> legacy;
  final LocalizedText? about;
  final EvidenceStatus evidenceStatus;
  final List<String> sourceIds;

  factory Person.fromJson(Map<String, dynamic> json) => Person(
        id: json['id'] as String,
        name: LocalizedTextX.fromJson(json['name']) ?? {'en': json['id'] as String},
        portraitUrl: json['portraitUrl'] as String?,
        thumbnailUrl: json['thumbnailUrl'] as String?,
        dayOfYear: json['dayOfYear'] as int?,
        yearDisplay: LocalizedTextX.fromJson(json['yearDisplay']),
        shortDescription: LocalizedTextX.fromJson(json['shortDescription']),
        biography: LocalizedTextX.fromJson(json['biography']),
        legacy: (json['legacy'] as List<dynamic>? ?? [])
            .map((e) => LegacyItem.fromJson(e as Map<String, dynamic>))
            .toList(),
        about: LocalizedTextX.fromJson(json['about']),
        evidenceStatus: EvidenceStatus.fromKey(json['evidenceStatus'] as String?),
        sourceIds: (json['sourceIds'] as List<dynamic>? ?? []).map((e) => e.toString()).toList(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        if (portraitUrl != null) 'portraitUrl': portraitUrl,
        if (thumbnailUrl != null) 'thumbnailUrl': thumbnailUrl,
        if (dayOfYear != null) 'dayOfYear': dayOfYear,
        if (yearDisplay != null) 'yearDisplay': yearDisplay,
        if (shortDescription != null) 'shortDescription': shortDescription,
        if (biography != null) 'biography': biography,
        'legacy': legacy
            .map((l) => {'type': l.type, 'title': l.title, if (l.mediaUrl != null) 'mediaUrl': l.mediaUrl, if (l.caption != null) 'caption': l.caption})
            .toList(),
        if (about != null) 'about': about,
        'evidenceStatus': evidenceStatus.key,
        'sourceIds': sourceIds,
      };
}
