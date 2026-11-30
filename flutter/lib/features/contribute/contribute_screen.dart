import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/providers.dart';
import '../../core/design_system/tokens/app_spacing.dart';
import '../../core/design_system/widgets/manuscript_ornament.dart';
import '../../core/localization/generated/app_localizations.dart';
import '../../shared/models/evidence.dart';
import 'contribution_draft.dart';
import 'contribution_service.dart';

/// §29: the app's actual contribution mechanism. A structured form that
/// becomes a real, reviewable GitHub issue — deliberately not a live,
/// unmoderated database write, per the spec's own instruction that the
/// archive stay curated.
///
/// Accepts optional `category` and `topic` query parameters so context
/// pages (an event, a person) can deep-link in pre-filled — see
/// `/more/contribute?category=calendar&topic=Mehregan`.
class ContributeScreen extends ConsumerStatefulWidget {
  const ContributeScreen({super.key});

  @override
  ConsumerState<ContributeScreen> createState() => _ContributeScreenState();
}

class _ContributeScreenState extends ConsumerState<ContributeScreen> {
  final _service = ContributionService();

  ContributionCategory _category = ContributionCategory.other;
  final _topicController = TextEditingController();
  final _claimController = TextEditingController();
  final _contextController = TextEditingController();
  final _nameController = TextEditingController();
  EvidenceStatus? _evidenceStatus;
  final List<(TextEditingController title, TextEditingController url)> _sourceControllers = [];

  bool _initializedFromQuery = false;

  @override
  void dispose() {
    _topicController.dispose();
    _claimController.dispose();
    _contextController.dispose();
    _nameController.dispose();
    for (final pair in _sourceControllers) {
      pair.$1.dispose();
      pair.$2.dispose();
    }
    super.dispose();
  }

  void _prefillFromQueryOnce(BuildContext context) {
    if (_initializedFromQuery) return;
    _initializedFromQuery = true;
    final params = GoRouterState.of(context).uri.queryParameters;
    final categoryParam = params['category'];
    final topicParam = params['topic'];
    if (categoryParam != null) {
      _category = ContributionCategory.values.firstWhere(
        (c) => c.name == categoryParam,
        orElse: () => ContributionCategory.other,
      );
    }
    if (topicParam != null) _topicController.text = topicParam;
  }

  void _addSourceRow() {
    setState(() => _sourceControllers.add((TextEditingController(), TextEditingController())));
  }

  void _removeSourceRow(int index) {
    setState(() {
      _sourceControllers[index].$1.dispose();
      _sourceControllers[index].$2.dispose();
      _sourceControllers.removeAt(index);
    });
  }

  ContributionDraft _buildDraft() => ContributionDraft(
        category: _category,
        topic: _topicController.text,
        claim: _claimController.text,
        proposedEvidenceKey: _evidenceStatus?.key,
        sources: _sourceControllers
            .where((pair) => pair.$1.text.trim().isNotEmpty)
            .map((pair) => DraftSource(title: pair.$1.text.trim(), url: pair.$2.text.trim().isEmpty ? null : pair.$2.text.trim()))
            .toList(),
        contributorName: _nameController.text,
        context: _contextController.text,
      );

  Future<void> _reviewAndSubmit() async {
    final l10n = AppLocalizations.of(context)!;
    final draft = _buildDraft();

    if (!draft.isValid) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.contributeMissingFields)));
      return;
    }

    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => _ReviewSheet(body: _service.buildIssueBody(draft), title: _service.buildIssueTitle(draft)),
    );
    if (confirmed != true || !mounted) return;

    final prefs = await ref.read(localPrefsProvider.future);
    final uri = _service.buildIssueUri(draft);
    await launchUrl(uri, mode: LaunchMode.externalApplication);
    await prefs.setLastContributionSubmittedAt(DateTime.now());
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.contributeOpenedSnackbar)));
    }
  }

  @override
  Widget build(BuildContext context) {
    _prefillFromQueryOnce(context);
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final prefsAsync = ref.watch(localPrefsProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.contributeTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.xxl),
        children: [
          Text(l10n.contributeIntro, style: theme.textTheme.bodyLarge),
          const SizedBox(height: AppSpacing.xs),
          Text(l10n.contributeGithubExplainer, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.outline)),
          const SizedBox(height: AppSpacing.lg),
          const ManuscriptDivider(withMark: true),
          const SizedBox(height: AppSpacing.lg),
          Text(l10n.contributeCategoryLabel, style: theme.textTheme.labelLarge),
          const SizedBox(height: AppSpacing.xs),
          DropdownButtonFormField<ContributionCategory>(
            initialValue: _category,
            isExpanded: true,
            decoration: const InputDecoration(border: OutlineInputBorder()),
            items: [
              DropdownMenuItem(value: ContributionCategory.person, child: Text(l10n.contributeCategoryPerson)),
              DropdownMenuItem(value: ContributionCategory.shahnameh, child: Text(l10n.contributeCategoryShahnameh)),
              DropdownMenuItem(value: ContributionCategory.calendar, child: Text(l10n.contributeCategoryCalendar)),
              DropdownMenuItem(value: ContributionCategory.history, child: Text(l10n.contributeCategoryHistory)),
              DropdownMenuItem(value: ContributionCategory.other, child: Text(l10n.contributeCategoryOther)),
            ],
            onChanged: (value) => setState(() => _category = value ?? ContributionCategory.other),
          ),
          const SizedBox(height: AppSpacing.lg),
          TextField(
            controller: _topicController,
            decoration: InputDecoration(labelText: l10n.contributeTopicLabel, hintText: l10n.contributeTopicHint, border: const OutlineInputBorder()),
          ),
          const SizedBox(height: AppSpacing.lg),
          TextField(
            controller: _claimController,
            minLines: 3,
            maxLines: 8,
            decoration: InputDecoration(labelText: l10n.contributeClaimLabel, hintText: l10n.contributeClaimHint, border: const OutlineInputBorder()),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(l10n.contributeEvidenceLabel, style: theme.textTheme.labelLarge),
          const SizedBox(height: AppSpacing.xs),
          DropdownButtonFormField<EvidenceStatus?>(
            initialValue: _evidenceStatus,
            isExpanded: true,
            decoration: const InputDecoration(border: OutlineInputBorder()),
            items: [
              DropdownMenuItem<EvidenceStatus?>(value: null, child: Text(l10n.contributeEvidenceUnsure)),
              ...EvidenceStatus.values.map((status) => DropdownMenuItem<EvidenceStatus?>(value: status, child: Text(status.fallbackLabel()))),
            ],
            onChanged: (value) => setState(() => _evidenceStatus = value),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(l10n.contributeSourcesLabel, style: theme.textTheme.labelLarge),
          const SizedBox(height: AppSpacing.xs),
          for (var i = 0; i < _sourceControllers.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      children: [
                        TextField(
                          controller: _sourceControllers[i].$1,
                          decoration: InputDecoration(hintText: l10n.contributeSourceTitleHint, border: const OutlineInputBorder(), isDense: true),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        TextField(
                          controller: _sourceControllers[i].$2,
                          decoration: InputDecoration(hintText: l10n.contributeSourceUrlHint, border: const OutlineInputBorder(), isDense: true),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.contributeRemoveSource,
                    icon: const Icon(Icons.close, size: 18),
                    onPressed: () => _removeSourceRow(i),
                  ),
                ],
              ),
            ),
          OutlinedButton.icon(
            onPressed: _addSourceRow,
            icon: const Icon(Icons.add, size: 16),
            label: Text(l10n.contributeAddSource),
          ),
          const SizedBox(height: AppSpacing.lg),
          TextField(
            controller: _contextController,
            minLines: 2,
            maxLines: 5,
            decoration: InputDecoration(labelText: l10n.contributeContextLabel, border: const OutlineInputBorder()),
          ),
          const SizedBox(height: AppSpacing.lg),
          TextField(
            controller: _nameController,
            decoration: InputDecoration(labelText: l10n.contributeNameLabel, border: const OutlineInputBorder()),
          ),
          const SizedBox(height: AppSpacing.xl),
          prefsAsync.when(
            data: (prefs) {
              final remaining = _service.remainingCooldown(prefs);
              if (remaining != null) {
                return Text(l10n.contributeCooldownMessage, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.outline));
              }
              return FilledButton(onPressed: _reviewAndSubmit, child: Text(l10n.contributeReviewButton));
            },
            loading: () => const SizedBox.shrink(),
            error: (e, s) => FilledButton(onPressed: _reviewAndSubmit, child: Text(l10n.contributeReviewButton)),
          ),
        ],
      ),
    );
  }
}

class _ReviewSheet extends StatelessWidget {
  const _ReviewSheet({required this.title, required this.body});
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: EdgeInsets.only(
        left: AppSpacing.lg,
        right: AppSpacing.lg,
        top: AppSpacing.md,
        bottom: MediaQuery.of(context).viewInsets.bottom + AppSpacing.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.contributeReviewTitle, style: theme.textTheme.titleLarge),
          const SizedBox(height: AppSpacing.md),
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.4),
            child: SingleChildScrollView(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(border: Border.all(color: theme.dividerColor), borderRadius: BorderRadius.circular(AppSpacing.radiusMd)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: theme.textTheme.titleMedium),
                    const SizedBox(height: AppSpacing.sm),
                    Text(body, style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(onPressed: () => Navigator.of(context).pop(false), child: Text(l10n.contributeReviewCancel)),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: FilledButton(onPressed: () => Navigator.of(context).pop(true), child: Text(l10n.contributeReviewConfirm)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
