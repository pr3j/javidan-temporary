import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/design_system/tokens/app_spacing.dart';
import '../../core/design_system/widgets/manuscript_ornament.dart';
import '../../core/localization/generated/app_localizations.dart';
import 'donation_service.dart';

/// §27, §51. No pressure, no dark patterns, nothing locked behind payment.
/// Honest, once, on a dedicated screen — never a popup.
class DonationScreen extends StatelessWidget {
  const DonationScreen({super.key, this.donationService = const JavidanDonationService()});
  final DonationService donationService;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final methods = donationService.availableMethods();

    return Scaffold(
      appBar: AppBar(title: Text(l10n.donationTitle)),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          const IlluminatedCorner(size: 32),
          const SizedBox(height: AppSpacing.md),
          Text(l10n.donationBody, style: theme.textTheme.bodyLarge),
          const SizedBox(height: AppSpacing.xl),
          const ManuscriptDivider(withMark: true),
          const SizedBox(height: AppSpacing.lg),
          if (methods.isEmpty)
            Text(l10n.donationMethodsComingSoon, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.outline))
          else
            ...methods.map(
              (m) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: OutlinedButton(
                  onPressed: () => launchUrl(Uri.parse(m.url), mode: LaunchMode.externalApplication),
                  child: Align(alignment: Alignment.centerLeft, child: Text(m.label)),
                ),
              ),
            ),
          const SizedBox(height: AppSpacing.md),
          OutlinedButton.icon(
            onPressed: () => context.push('/more/supporters'),
            icon: const Icon(Icons.favorite_border, size: 16),
            label: Text(l10n.supportersEntryPoint),
          ),
        ],
      ),
    );
  }
}
