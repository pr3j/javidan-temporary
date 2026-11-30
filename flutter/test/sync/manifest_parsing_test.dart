import 'package:flutter_test/flutter_test.dart';
import 'package:javidan/shared/models/content_manifest.dart';

void main() {
  group('ContentManifest', () {
    test('parses a well-formed manifest', () {
      final manifest = ContentManifest.fromJson({
        'schema_version': 1,
        'content_version': 12,
        'datasets': {'calendar': 4, 'people': 8, 'shahnameh': 3, 'history': 2},
        'languages': ['fa', 'en', 'de'],
      });

      expect(manifest.schemaVersion, 1);
      expect(manifest.contentVersion, 12);
      expect(manifest.datasets['people'], 8);
      expect(manifest.languages, containsAll(['fa', 'en', 'de']));
    });

    test('falls back gracefully on a missing datasets field', () {
      final manifest = ContentManifest.fromJson({'schema_version': 1, 'content_version': 1});
      expect(manifest.datasets, isEmpty);
    });

    test('changedSince returns only datasets with a newer remote version', () {
      final manifest = ContentManifest.fromJson({
        'schema_version': 1,
        'content_version': 12,
        'datasets': {'people': 8, 'shahnameh': 3, 'calendar': 4},
      });

      final changed = manifest.changedSince({'people': 8, 'shahnameh': 1, 'calendar': 4});

      expect(changed, {'shahnameh': 3});
    });

    test('changedSince treats an unseen dataset as version 0 locally', () {
      final manifest = ContentManifest.fromJson({
        'schema_version': 1,
        'content_version': 1,
        'datasets': {'people': 1},
      });

      final changed = manifest.changedSince({});

      expect(changed, {'people': 1});
    });

    test('changedSince returns nothing when everything is up to date', () {
      final manifest = ContentManifest.fromJson({
        'schema_version': 1,
        'content_version': 1,
        'datasets': {'people': 3},
      });

      expect(manifest.changedSince({'people': 3}), isEmpty);
    });
  });
}
