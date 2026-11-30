import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:javidan/core/localization/generated/app_localizations.dart';

/// §21: the application must support genuine right-to-left layout for
/// Persian, not just right-to-left-looking text inside an otherwise
/// left-to-right shell. This verifies what `Directionality.of(context)`
/// actually resolves to for each supported locale — the same API real
/// screens rely on implicitly (Row, directional padding, and so on) —
/// and that AppLocalizations resolves distinct, correctly-scripted
/// strings per locale rather than silently falling back to one language.
void main() {
  Future<TextDirection> pumpAndGetDirection(WidgetTester tester, Locale locale) async {
    late TextDirection captured;
    await tester.pumpWidget(
      MaterialApp(
        locale: locale,
        supportedLocales: const [Locale('fa'), Locale('en'), Locale('de')],
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: Builder(
          builder: (context) {
            captured = Directionality.of(context);
            return Scaffold(body: Text(AppLocalizations.of(context)!.appName));
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    return captured;
  }

  testWidgets('Persian locale resolves to right-to-left layout direction', (tester) async {
    final direction = await pumpAndGetDirection(tester, const Locale('fa'));
    expect(direction, TextDirection.rtl);
  });

  testWidgets('English locale resolves to left-to-right layout direction', (tester) async {
    final direction = await pumpAndGetDirection(tester, const Locale('en'));
    expect(direction, TextDirection.ltr);
  });

  testWidgets('German locale resolves to left-to-right layout direction', (tester) async {
    final direction = await pumpAndGetDirection(tester, const Locale('de'));
    expect(direction, TextDirection.ltr);
  });

  testWidgets('the app name renders in its own script per locale, not one shared fallback', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('fa'),
        supportedLocales: const [Locale('fa'), Locale('en'), Locale('de')],
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: Builder(
          builder: (context) => Scaffold(body: Text(AppLocalizations.of(context)!.appName)),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('جاویدان'), findsOneWidget);
    expect(find.text('Javidan'), findsNothing);
  });
}
