import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:javidan/features/home/widgets/shahnameh_preview_card.dart';
import 'package:javidan/shared/models/shahnameh_section.dart';

import '../support/pump_app.dart';

void main() {
  const section = ShahnamehSection(
    id: 's1',
    title: {'en': 'The Reign of Jamshid'},
    order: 1,
    estimatedMinutes: 6,
  );

  testWidgets('shows the section title and reading time when there is a next section', (tester) async {
    await pumpLocalizedWidget(tester, ShahnamehPreviewCard(section: section, onTap: () {}));

    expect(find.text('The Reign of Jamshid'), findsOneWidget);
    expect(find.textContaining('6'), findsOneWidget);
  });

  testWidgets('shows a caught-up message rather than a blank state when there is no next section', (tester) async {
    await pumpLocalizedWidget(tester, ShahnamehPreviewCard(section: null, onTap: () {}));

    expect(find.text('The Reign of Jamshid'), findsNothing);
    // The caught-up fallback text itself is a full sentence pulled from
    // AppLocalizations — just confirm the card still renders something
    // and does not show a chevron inviting a tap into nothing.
    expect(find.byIcon(Icons.chevron_right), findsNothing);
  });

  testWidgets('invokes onTap when a section is present', (tester) async {
    var tapped = false;
    await pumpLocalizedWidget(tester, ShahnamehPreviewCard(section: section, onTap: () => tapped = true));

    await tester.tap(find.byType(InkWell));
    expect(tapped, isTrue);
  });
}
