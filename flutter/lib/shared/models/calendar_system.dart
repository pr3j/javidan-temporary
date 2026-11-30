import '../../core/utils/localized_text.dart';

/// A calendar system, e.g. the Shahanshahi Zoroastrian calendar.
///
/// Javidan deliberately preserves distinct calendar systems rather than
/// collapsing them into one generic "Persian calendar" (§15). Which
/// systems exist, their rules, and their relationships to each other are
/// defined by the research-backed content archive — this model is only
/// the container the app renders.
class CalendarSystem {
  const CalendarSystem({
    required this.id,
    required this.name,
    this.description,
    this.isDefault = false,
  });

  final String id;
  final LocalizedText name;
  final LocalizedText? description;
  final bool isDefault;

  factory CalendarSystem.fromJson(Map<String, dynamic> json) => CalendarSystem(
        id: json['id'] as String,
        name: LocalizedTextX.fromJson(json['name']) ?? {'en': json['id'] as String},
        description: LocalizedTextX.fromJson(json['description']),
        isDefault: json['isDefault'] as bool? ?? false,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        if (description != null) 'description': description,
        'isDefault': isDefault,
      };
}
