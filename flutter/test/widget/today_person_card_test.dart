import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:javidan/core/localization/generated/app_localizations.dart';
import 'package:javidan/features/home/widgets/today_person_card.dart';
import 'package:javidan/shared/models/evidence.dart';
import 'package:javidan/shared/models/person.dart';

void main() {
  Future<void> pumpCard(WidgetTester tester, Person person) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        supportedLocales: const [Locale('en'), Locale('fa'), Locale('de')],
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: Scaffold(
          body: TodayPersonCard(person: person, onTap: () {}, reducedMotion: true),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('renders the person name and short description', (tester) async {
    const person = Person(
      id: 'demo-1',
      name: {'en': 'Rudaki'},
      shortDescription: {'en': 'A poet of the Samanid court.'},
      evidenceStatus: EvidenceStatus.traditional,
    );

    await pumpCard(tester, person);

    expect(find.text('Rudaki'), findsOneWidget);
    expect(find.text('A poet of the Samanid court.'), findsOneWidget);
  });

  testWidgets('invokes onTap when pressed', (tester) async {
    var tapped = false;
    const person = Person(id: 'demo-1', name: {'en': 'Rudaki'});

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        supportedLocales: const [Locale('en'), Locale('fa'), Locale('de')],
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: Scaffold(
          body: TodayPersonCard(person: person, onTap: () => tapped = true, reducedMotion: true),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(InkWell));
    expect(tapped, isTrue);
  });

  testWidgets('renders gracefully when optional fields are missing', (tester) async {
    const person = Person(id: 'demo-1', name: {'en': 'Unnamed Record'});
    await pumpCard(tester, person);
    expect(find.text('Unnamed Record'), findsOneWidget);
  });
}
