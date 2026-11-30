import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:javidan/core/design_system/widgets/section_header.dart';

import '../support/pump_app.dart';

void main() {
  testWidgets('shows the title and, when supplied, the subtitle', (tester) async {
    await pumpLocalizedWidget(tester, const SectionHeader(title: 'Main title', subtitle: 'A subtitle'));

    expect(find.text('Main title'), findsOneWidget);
    expect(find.text('A subtitle'), findsOneWidget);
  });

  testWidgets('omits the subtitle entirely when none is supplied', (tester) async {
    await pumpLocalizedWidget(tester, const SectionHeader(title: 'Main title'));

    expect(find.text('Main title'), findsOneWidget);
    expect(find.text('A subtitle'), findsNothing);
  });

  testWidgets('renders trailing content when supplied', (tester) async {
    await pumpLocalizedWidget(
      tester,
      const SectionHeader(title: 'Main title', trailing: Icon(Icons.chevron_right)),
    );

    expect(find.byIcon(Icons.chevron_right), findsOneWidget);
  });
}
