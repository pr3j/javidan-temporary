import '../../core/utils/localized_text.dart';
import 'evidence.dart';

/// A festival / observance record (§17). `dateRuleDisplay` is intentionally
/// a display string rather than a parsed rule object — actual date
/// resolution logic depends on the calendar-system research document and
/// must not be approximated here.
class CalendarEvent {
  const CalendarEvent({
    required this.id,
    required this.name,
    required this.calendarSystemId,
    this.alternateNames = const [],
    this.dateRuleDisplay,
    this.meaning,
    this.historicalBackground,
    this.modernPractice,
    this.regionalVariation,
    this.associatedFigureIds = const [],
    this.evidenceStatus = EvidenceStatus.unknown,
    this.sourceIds = const [],
  });

  final String id;
  final LocalizedText name;
  final String calendarSystemId;
  final List<String> alternateNames;
  final LocalizedText? dateRuleDisplay;
  final LocalizedText? meaning;
  final LocalizedText? historicalBackground;
  final LocalizedText? modernPractice;
  final LocalizedText? regionalVariation;
  final List<String> associatedFigureIds;
  final EvidenceStatus evidenceStatus;
  final List<String> sourceIds;

  factory CalendarEvent.fromJson(Map<String, dynamic> json) => CalendarEvent(
        id: json['id'] as String,
        name: LocalizedTextX.fromJson(json['name']) ?? {'en': json['id'] as String},
        calendarSystemId: json['calendarSystemId'] as String? ?? '',
        alternateNames: (json['alternateNames'] as List<dynamic>? ?? []).map((e) => e.toString()).toList(),
        dateRuleDisplay: LocalizedTextX.fromJson(json['dateRuleDisplay']),
        meaning: LocalizedTextX.fromJson(json['meaning']),
        historicalBackground: LocalizedTextX.fromJson(json['historicalBackground']),
        modernPractice: LocalizedTextX.fromJson(json['modernPractice']),
        regionalVariation: LocalizedTextX.fromJson(json['regionalVariation']),
        associatedFigureIds: (json['associatedFigureIds'] as List<dynamic>? ?? []).map((e) => e.toString()).toList(),
        evidenceStatus: EvidenceStatus.fromKey(json['evidenceStatus'] as String?),
        sourceIds: (json['sourceIds'] as List<dynamic>? ?? []).map((e) => e.toString()).toList(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'calendarSystemId': calendarSystemId,
        'alternateNames': alternateNames,
        if (dateRuleDisplay != null) 'dateRuleDisplay': dateRuleDisplay,
        if (meaning != null) 'meaning': meaning,
        if (historicalBackground != null) 'historicalBackground': historicalBackground,
        if (modernPractice != null) 'modernPractice': modernPractice,
        if (regionalVariation != null) 'regionalVariation': regionalVariation,
        'associatedFigureIds': associatedFigureIds,
        'evidenceStatus': evidenceStatus.key,
        'sourceIds': sourceIds,
      };
}
