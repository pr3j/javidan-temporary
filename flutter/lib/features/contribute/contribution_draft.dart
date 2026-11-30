/// One source citation attached to a draft submission. Deliberately the
/// same shape as [Source] in shared/models — a contribution IS a proposed
/// Source/claim pair, just not yet reviewed or in the archive.
class DraftSource {
  const DraftSource({required this.title, this.url});
  final String title;
  final String? url;
}

/// The categories a contribution can be about. "calendar" exists because
/// this whole feature exists to unblock exactly that gap (§15, §29).
enum ContributionCategory { person, shahnameh, calendar, history, other }

extension ContributionCategoryLabel on ContributionCategory {
  String get githubLabel {
    switch (this) {
      case ContributionCategory.person:
        return 'topic: people';
      case ContributionCategory.shahnameh:
        return 'topic: shahnameh';
      case ContributionCategory.calendar:
        return 'topic: calendar';
      case ContributionCategory.history:
        return 'topic: history';
      case ContributionCategory.other:
        return 'topic: other';
    }
  }
}

/// A community research submission in progress. Nothing here is
/// persisted locally beyond the form's own lifetime — the submission's
/// real home is the GitHub issue it becomes (§29: "reviewable through
/// the project's GitHub/content workflow... a curated archive", not an
/// unmoderated social system living inside the app itself).
class ContributionDraft {
  const ContributionDraft({
    required this.category,
    required this.topic,
    required this.claim,
    this.proposedEvidenceKey,
    this.sources = const [],
    this.contributorName,
    this.context,
  });

  final ContributionCategory category;
  final String topic;
  final String claim;

  /// The contributor's own honest guess at evidence status (an
  /// [EvidenceStatus] key) — reviewers can and should revise it. Letting
  /// contributors self-assess is part of making scholarly caution a
  /// shared habit, not just an app feature (§54).
  final String? proposedEvidenceKey;

  final List<DraftSource> sources;
  final String? contributorName;

  /// Optional free-text context, e.g. "I found this while reading the
  /// event page for Mehregan and noticed X wasn't sourced."
  final String? context;

  bool get isValid => topic.trim().isNotEmpty && claim.trim().isNotEmpty;
}
