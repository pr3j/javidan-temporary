/// A record's localized text is delivered as `{"fa": "...", "en": "...", "de": "..."}`.
/// This is a helper for picking the right one with a sane fallback chain.
typedef LocalizedText = Map<String, String>;

extension LocalizedTextX on LocalizedText? {
  /// Returns the string for [localeCode], falling back to English, then to
  /// whichever value happens to exist, then to an empty string. Never
  /// throws — missing fields are common and must be handled gracefully (§10).
  String pick(String localeCode) {
    final map = this;
    if (map == null || map.isEmpty) return '';
    return map[localeCode] ?? map['en'] ?? map.values.first;
  }

  static LocalizedText? fromJson(dynamic json) {
    if (json == null) return null;
    if (json is String) return {'en': json};
    if (json is Map) {
      return json.map((key, value) => MapEntry(key.toString(), value.toString()));
    }
    return null;
  }
}
