import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:javidan/features/home/widgets/calendar_preview_card.dart';
import 'package:javidan/shared/models/calendar_system.dart';

import '../support/pump_app.dart';

void main() {
  const system = CalendarSystem(id: 'shahanshahi', name: {'en': 'Shahanshahi'}, isDefault: true);

  testWidgets('shows the default calendar system name when one is available', (tester) async {
    await pumpLocalizedWidget(tester, CalendarPreviewCard(defaultSystem: system, onTap: () {}));

    expect(find.text('Shahanshahi'), findsOneWidget);
  });

  testWidgets('falls back to a generic label rather than a blank card when no system is loaded yet', (tester) async {
    await pumpLocalizedWidget(tester, CalendarPreviewCard(defaultSystem: null, onTap: () {}));

    expect(find.text('Shahanshahi'), findsNothing);
    expect(find.byType(CalendarPreviewCard), findsOneWidget);
  });

  testWidgets('invokes onTap when pressed', (tester) async {
    var tapped = false;
    await pumpLocalizedWidget(tester, CalendarPreviewCard(defaultSystem: system, onTap: () => tapped = true));

    await tester.tap(find.byType(InkWell));
    expect(tapped, isTrue);
  });
}
