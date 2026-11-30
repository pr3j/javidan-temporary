import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/providers.dart';
import '../../core/design_system/tokens/app_spacing.dart';
import '../../core/design_system/widgets/app_states.dart';
import '../../core/localization/generated/app_localizations.dart';
import '../../shared/models/source.dart';

/// §11: provenance made legible. Anywhere the app references a source id,
/// it should be tappable through to this screen — full citation detail,
/// never hidden behind a vague "source" label.
final _sourceProvider = FutureProvider.family<Source?, String>(
  (ref, id) => ref.watch(sourceRepositoryProvider).getById(id),
);

class SourceProvenanceScreen extends ConsumerWidget {
  const SourceProvenanceScreen({super.key, required this.sourceId});
  final String sourceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;
    final sourceAsync = ref.watch(_sourceProvider(sourceId));

    return Scaffold(
      appBar: AppBar(title: Text(l10n.personSourcesTitle)),
      body: sourceAsync.when(
        data: (source) {
          if (source == null) {
            return Center(child: EmptyState(title: l10n.errorContentUnavailableTitle));
          }
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              Text(source.title.pick(locale), style: theme.textTheme.headlineMedium),
              const SizedBox(height: AppSpacing.md),
              if (source.author != null) _row(theme, l10n.sourceAuthorLabel, source.author!),
              if (source.publication != null) _row(theme, l10n.sourcePublicationLabel, source.publication!),
              if (source.date != null) _row(theme, l10n.sourceDateLabel, source.date!),
              if (source.notes != null) ...[
                const SizedBox(height: AppSpacing.md),
                Text(source.notes!.pick(locale), style: theme.textTheme.bodyMedium),
              ],
              if (source.url != null) ...[
                const SizedBox(height: AppSpacing.lg),
                OutlinedButton.icon(
                  onPressed: () => launchUrl(Uri.parse(source.url!), mode: LaunchMode.externalApplication),
                  icon: const Icon(Icons.open_in_new, size: 16),
                  label: Text(l10n.sourceOpenLink),
                ),
              ],
            ],
          );
        },
        loading: () => const LoadingState(),
        error: (error, stack) => ErrorState(title: l10n.errorGenericTitle, onRetry: () => ref.invalidate(_sourceProvider(sourceId))),
      ),
    );
  }

  Widget _row(ThemeData theme, String label, String value) => Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.xs),
        child: RichText(
          text: TextSpan(
            style: theme.textTheme.bodyMedium,
            children: [
              TextSpan(text: '$label: ', style: TextStyle(color: theme.colorScheme.outline)),
              TextSpan(text: value),
            ],
          ),
        ),
      );
}
