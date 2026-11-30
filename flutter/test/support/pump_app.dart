import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:javidan/core/localization/generated/app_localizations.dart';

/// Shared widget-test scaffolding. Every widget test needs the same
/// localization delegates and supported locales wired up — this collects
/// that boilerplate in one place instead of repeating it per test file
/// (see test/widget/today_person_card_test.dart, which predates this
/// helper and still has the boilerplate inline).
Future<void> pumpLocalizedWidget(
  WidgetTester tester,
  Widget child, {
  Locale locale = const Locale('en'),
  bool settle = true,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      locale: locale,
      supportedLocales: const [Locale('en'), Locale('fa'), Locale('de')],
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: Scaffold(body: child),
    ),
  );
  if (settle) await tester.pumpAndSettle();
}
