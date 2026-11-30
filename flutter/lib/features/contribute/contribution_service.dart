import '../../core/storage/local_prefs.dart';
import '../opensource/open_source_screen.dart';
import 'contribution_draft.dart';

/// Turns a [ContributionDraft] into a pre-filled GitHub issue, and applies
/// a light local cooldown between submissions.
///
/// On anti-spam (read before assuming this is "done"): there is no
/// backend here that accepts submissions directly — every contribution
/// becomes a real issue through GitHub's own authenticated web flow. That
/// is already meaningfully bot-resistant: there's no API endpoint for a
/// bot to hit directly, filing an issue requires a real GitHub account,
/// and GitHub's own abuse/rate-limit systems apply on top of whatever
/// this app does. The cooldown below is NOT bot protection — it's a
/// courtesy throttle against accidental double-taps and repeated
/// low-effort submissions from a real, single device. If this project
/// ever adds a backend that accepts submissions directly (bypassing
/// GitHub), THAT is the point real bot defense (e.g. Turnstile/hCaptcha
/// plus server-side rate limiting) becomes necessary — it isn't yet,
/// because there's nothing directly reachable to spam.
class ContributionService {
  ContributionService({DateTime Function()? now}) : _now = now ?? DateTime.now;

  final DateTime Function() _now;

  static const cooldown = Duration(minutes: 2);

  bool canSubmitNow(LocalPrefs prefs) {
    final last = prefs.lastContributionSubmittedAt;
    if (last == null) return true;
    return _now().difference(last) >= cooldown;
  }

  /// Null if a submission can happen right now.
  Duration? remainingCooldown(LocalPrefs prefs) {
    final last = prefs.lastContributionSubmittedAt;
    if (last == null) return null;
    final elapsed = _now().difference(last);
    if (elapsed >= cooldown) return null;
    return cooldown - elapsed;
  }

  String buildIssueTitle(ContributionDraft draft) => '[Community Research] ${draft.topic.trim()}';

  String buildIssueBody(ContributionDraft draft) {
    final buffer = StringBuffer()
      ..writeln('**Category:** ${draft.category.name}')
      ..writeln()
      ..writeln('**Claim / content proposed:**')
      ..writeln(draft.claim.trim())
      ..writeln();

    if (draft.proposedEvidenceKey != null) {
      buffer
        ..writeln('**Contributor\'s proposed evidence status:** ${draft.proposedEvidenceKey}')
        ..writeln('*(Reviewers: please confirm or revise this — it is the contributor\'s own honest guess, not a ruling.)*')
        ..writeln();
    }

    if (draft.sources.isNotEmpty) {
      buffer.writeln('**Sources:**');
      for (final source in draft.sources) {
        buffer.writeln(source.url != null ? '- ${source.title} — ${source.url}' : '- ${source.title}');
      }
      buffer.writeln();
    } else {
      buffer
        ..writeln('**Sources:** _none provided yet — please add if you can._')
        ..writeln();
    }

    if (draft.context != null && draft.context!.trim().isNotEmpty) {
      buffer
        ..writeln('**Additional context:**')
        ..writeln(draft.context!.trim())
        ..writeln();
    }

    if (draft.contributorName != null && draft.contributorName!.trim().isNotEmpty) {
      buffer.writeln('**Submitted via the app by:** ${draft.contributorName!.trim()}');
    } else {
      buffer.writeln('**Submitted via the app by:** (anonymous)');
    }

    return buffer.toString();
  }

  /// Builds the GitHub "new issue" URL with the title/body/label
  /// pre-filled. [repoUrl] defaults to [OpenSourceConfig.repoUrl] — pass
  /// it explicitly in tests, since the default is a placeholder until a
  /// real repository exists.
  Uri buildIssueUri(ContributionDraft draft, {String? repoUrl}) {
    final base = (repoUrl ?? OpenSourceConfig.repoUrl).trim();
    final normalized = base.endsWith('/') ? base.substring(0, base.length - 1) : base;
    return Uri.parse('$normalized/issues/new').replace(queryParameters: {
      'title': buildIssueTitle(draft),
      'body': buildIssueBody(draft),
      'labels': 'community-research,${draft.category.githubLabel}',
    });
  }
}
