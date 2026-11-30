import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:javidan/core/storage/local_prefs.dart';
import 'package:javidan/features/contribute/contribution_draft.dart';
import 'package:javidan/features/contribute/contribution_service.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    LocalPrefs.resetForTest();
  });

  const draft = ContributionDraft(
    category: ContributionCategory.calendar,
    topic: 'Mehregan',
    claim: 'The modern date commonly cited needs a citation to a primary source.',
    proposedEvidenceKey: 'traditional',
    sources: [DraftSource(title: 'Encyclopaedia Iranica', url: 'https://iranicaonline.org/x')],
    contributorName: 'A visitor',
    context: 'Found while reading the event page.',
  );

  group('issue building', () {
    test('title is prefixed and carries the topic', () {
      final service = ContributionService();
      expect(service.buildIssueTitle(draft), '[Community Research] Mehregan');
    });

    test('body includes the claim, sources, evidence guess, and contributor name', () {
      final service = ContributionService();
      final body = service.buildIssueBody(draft);

      expect(body, contains('calendar'));
      expect(body, contains('needs a citation to a primary source'));
      expect(body, contains('Encyclopaedia Iranica'));
      expect(body, contains('https://iranicaonline.org/x'));
      expect(body, contains('traditional'));
      expect(body, contains('A visitor'));
      expect(body, contains('Found while reading the event page'));
    });

    test('body handles a draft with no sources and no name gracefully', () {
      const bare = ContributionDraft(category: ContributionCategory.other, topic: 'X', claim: 'Y');
      final service = ContributionService();
      final body = service.buildIssueBody(bare);

      expect(body, contains('none provided yet'));
      expect(body, contains('(anonymous)'));
    });

    test('issue URI carries the title and body as query parameters and a category label', () {
      final service = ContributionService();
      final uri = service.buildIssueUri(draft, repoUrl: 'https://github.com/example/javidan');

      expect(uri.toString(), startsWith('https://github.com/example/javidan/issues/new?'));
      expect(uri.queryParameters['title'], '[Community Research] Mehregan');
      expect(uri.queryParameters['body'], contains('needs a citation to a primary source'));
      expect(uri.queryParameters['labels'], contains('community-research'));
      expect(uri.queryParameters['labels'], contains('topic: calendar'));
    });

    test('issue URI strips a trailing slash from the repo URL before appending the path', () {
      final service = ContributionService();
      final uri = service.buildIssueUri(draft, repoUrl: 'https://github.com/example/javidan/');

      expect(uri.toString(), startsWith('https://github.com/example/javidan/issues/new?'));
      expect(uri.toString(), isNot(contains('javidan//issues')));
    });
  });

  group('cooldown', () {
    test('a fresh install with no prior submission can submit immediately', () async {
      final prefs = await LocalPrefs.instance();
      final service = ContributionService();

      expect(service.canSubmitNow(prefs), isTrue);
      expect(service.remainingCooldown(prefs), isNull);
    });

    test('submitting starts a cooldown that blocks an immediate second submission', () async {
      final prefs = await LocalPrefs.instance();
      final fixedNow = DateTime(2026, 1, 1, 12, 0, 0);
      final service = ContributionService(now: () => fixedNow);

      await prefs.setLastContributionSubmittedAt(fixedNow);

      expect(service.canSubmitNow(prefs), isFalse);
      expect(service.remainingCooldown(prefs), ContributionService.cooldown);
    });

    test('the cooldown clears once enough time has passed', () async {
      final prefs = await LocalPrefs.instance();
      final submittedAt = DateTime(2026, 1, 1, 12, 0, 0);
      await prefs.setLastContributionSubmittedAt(submittedAt);

      final later = submittedAt.add(ContributionService.cooldown).add(const Duration(seconds: 1));
      final service = ContributionService(now: () => later);

      expect(service.canSubmitNow(prefs), isTrue);
      expect(service.remainingCooldown(prefs), isNull);
    });
  });
}
