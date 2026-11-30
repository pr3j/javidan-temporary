/// The small, cheap-to-fetch manifest the sync engine polls (§5).
class ContentManifest {
  const ContentManifest({
    required this.schemaVersion,
    required this.contentVersion,
    required this.datasets,
    this.languages = const ['fa', 'en', 'de'],
  });

  final int schemaVersion;
  final int contentVersion;

  /// dataset name -> version, e.g. {'people': 8, 'shahnameh': 3}.
  final Map<String, int> datasets;
  final List<String> languages;

  factory ContentManifest.fromJson(Map<String, dynamic> json) => ContentManifest(
        schemaVersion: json['schema_version'] as int? ?? 1,
        contentVersion: json['content_version'] as int? ?? 0,
        datasets: (json['datasets'] as Map<String, dynamic>? ?? {})
            .map((key, value) => MapEntry(key, value as int)),
        languages: (json['languages'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? const ['fa', 'en', 'de'],
      );

  /// Datasets whose remote version is newer than what we have locally.
  Map<String, int> changedSince(Map<String, int> localVersions) {
    final changed = <String, int>{};
    for (final entry in datasets.entries) {
      final local = localVersions[entry.key] ?? 0;
      if (entry.value > local) changed[entry.key] = entry.value;
    }
    return changed;
  }
}
