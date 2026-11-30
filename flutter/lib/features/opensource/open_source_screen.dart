import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/design_system/tokens/app_spacing.dart';
import '../../core/localization/generated/app_localizations.dart';

/// §28, §52-53: the repository as first-class identity, not an afterthought.
///
/// TODO(opensource): set the real repository URL and license once decided.
class OpenSourceConfig {
  static const repoUrl = 'https://github.com/mh3nj/javidan-mobile';
  static const licenseName = 'MIT'; // TODO — confirm actual chosen license
  static const contentLicenseNote =
      'Application source code and archive content (texts, photographs, '
      'translations, portraits) may carry different licenses. See CONTENT_LICENSE '
      'in the repository for content-specific terms.';
}

class OpenSourceScreen extends StatelessWidget {
  const OpenSourceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.openSourceTitle)),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Text(
            'Javidan is free and open source. The code is public so it can be '
            'verified, improved, and trusted — by anyone.',
            style: theme.textTheme.bodyLarge,
          ),
          const SizedBox(height: AppSpacing.lg),
          FilledButton.icon(
            onPressed: () => launchUrl(Uri.parse(OpenSourceConfig.repoUrl), mode: LaunchMode.externalApplication),
            icon: const Icon(Icons.code, size: 18),
            label: Text(l10n.openSourceViewRepo),
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(l10n.openSourceLicense, style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.xs),
          Text(OpenSourceConfig.licenseName, style: theme.textTheme.bodyMedium),
          const SizedBox(height: AppSpacing.lg),
          Text(
            OpenSourceConfig.contentLicenseNote,
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.outline),
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(l10n.contributeTitle, style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.xs),
          Text(l10n.contributeGithubExplainer, style: theme.textTheme.bodyMedium),
          const SizedBox(height: AppSpacing.md),
          OutlinedButton.icon(
            onPressed: () => context.push('/more/contribute'),
            icon: const Icon(Icons.edit_note_outlined, size: 16),
            label: Text(l10n.contributeEntryPoint),
          ),
        ],
      ),
    );
  }
}
