import 'package:flutter_test/flutter_test.dart';
import 'package:javidan/shared/models/evidence.dart';

void main() {
  group('EvidenceStatus', () {
    test('fromKey parses known keys', () {
      expect(EvidenceStatus.fromKey('attested'), EvidenceStatus.attested);
      expect(EvidenceStatus.fromKey('probable'), EvidenceStatus.probable);
      expect(EvidenceStatus.fromKey('traditional'), EvidenceStatus.traditional);
      expect(EvidenceStatus.fromKey('reconstructed'), EvidenceStatus.reconstructed);
      expect(EvidenceStatus.fromKey('disputed'), EvidenceStatus.disputed);
    });

    test('fromKey falls back to unknown for null or unrecognized input', () {
      expect(EvidenceStatus.fromKey(null), EvidenceStatus.unknown);
      expect(EvidenceStatus.fromKey('not-a-real-status'), EvidenceStatus.unknown);
    });

    test('every status has a non-empty fallback label and description', () {
      for (final status in EvidenceStatus.values) {
        expect(status.fallbackLabel(), isNotEmpty);
        expect(status.fallbackDescription(), isNotEmpty);
      }
    });

    test('key round-trips through fromKey', () {
      for (final status in EvidenceStatus.values) {
        expect(EvidenceStatus.fromKey(status.key), status);
      }
    });
  });
}
