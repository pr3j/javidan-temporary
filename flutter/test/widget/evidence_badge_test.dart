import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:javidan/core/design_system/widgets/evidence_badge.dart';
import 'package:javidan/shared/models/evidence.dart';

import '../support/pump_app.dart';

void main() {
  testWidgets('shows the fallback label when no localized label is supplied', (tester) async {
    await pumpLocalizedWidget(tester, const EvidenceBadge(status: EvidenceStatus.traditional));

    expect(find.text('Traditional'), findsOneWidget);
  });

  testWidgets('prefers a supplied label over the fallback', (tester) async {
    await pumpLocalizedWidget(
      tester,
      const EvidenceBadge(status: EvidenceStatus.attested, label: 'Custom label'),
    );

    expect(find.text('Custom label'), findsOneWidget);
    expect(find.text('Attested'), findsNothing);
  });

  testWidgets('tapping the badge opens an explanation sheet with the fallback description', (tester) async {
    await pumpLocalizedWidget(tester, const EvidenceBadge(status: EvidenceStatus.disputed));

    await tester.tap(find.byType(EvidenceBadge));
    await tester.pumpAndSettle();

    expect(find.textContaining('actively contested'), findsOneWidget);
  });

  testWidgets('every evidence status renders without throwing', (tester) async {
    for (final status in EvidenceStatus.values) {
      await pumpLocalizedWidget(tester, EvidenceBadge(status: status));
      expect(find.byType(EvidenceBadge), findsOneWidget);
    }
  });
}
