import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/design_system/tokens/app_spacing.dart';
import '../../core/design_system/widgets/manuscript_ornament.dart';
import '../../core/localization/generated/app_localizations.dart';

/// §26, §50: not a corporate "About Us" — a personal note. The philosophy
/// per the spec: "The person who made this should be known, but the
/// archive belongs to everyone."
class CreatorProfile {
  static const name = 'Mohsen Jafari';

  /// A photo, added once one exists. Two ways to set this, neither
  /// requiring a code change beyond this line:
  ///   - A URL on a site you already control, e.g.
  ///     'https://mh3n.com/creator.jpg' — works immediately, no other
  ///     changes needed.
  ///   - A bundled asset, e.g. 'assets/creator/portrait.jpg' — also add
  ///     the file under that path and list it in pubspec.yaml's
  ///     `flutter: assets:` section, or it will fail to load.
  /// Left null until a photo exists; the screen shows a plain icon
  /// placeholder instead, not a broken image.
  static const String? portraitAssetOrUrl = null;

  static const message = 'This project exists for the people and the culture it documents.';
  static const githubUrl = 'https://github.com/mh3nj';
  static const websiteUrl = 'https://mh3n.com';

  /// Additional links, shown alongside GitHub and the website. Order
  /// matches how they were provided.
  static const additionalLinks = <(String label, String url)>[
    ('Parsegan', 'https://parsegan.com'),
    ('Dahgan', 'https://dahgan.com'),
    ('Xing', 'https://www.xing.com/profile/Mohsen_Jafari093223/'),
  ];
}

class CreatorScreen extends StatelessWidget {
  const CreatorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.creatorTitle)),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          const IlluminatedCorner(size: 32),
          const SizedBox(height: AppSpacing.md),
          _CreatorAvatar(theme: theme),
          const SizedBox(height: AppSpacing.md),
          Text(CreatorProfile.name, style: theme.textTheme.headlineMedium),
          const SizedBox(height: AppSpacing.sm),
          Text(CreatorProfile.message, style: theme.textTheme.bodyLarge),
          const SizedBox(height: AppSpacing.xl),
          const ManuscriptDivider(withMark: true),
          const SizedBox(height: AppSpacing.lg),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              OutlinedButton.icon(
                onPressed: () => launchUrl(Uri.parse(CreatorProfile.githubUrl), mode: LaunchMode.externalApplication),
                icon: const Icon(Icons.code, size: 16),
                label: Text(l10n.creatorGithub),
              ),
              if (CreatorProfile.websiteUrl != null)
                OutlinedButton.icon(
                  onPressed: () => launchUrl(Uri.parse(CreatorProfile.websiteUrl!), mode: LaunchMode.externalApplication),
                  icon: const Icon(Icons.public, size: 16),
                  label: Text(l10n.creatorWebsite),
                ),
              for (final (label, url) in CreatorProfile.additionalLinks)
                OutlinedButton.icon(
                  onPressed: () => launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication),
                  icon: const Icon(Icons.link, size: 16),
                  label: Text(label),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.favorite_border),
            title: Text(l10n.settingsDonation),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/more/donation'),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.code_outlined),
            title: Text(l10n.settingsOpenSource),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/more/opensource'),
          ),
        ],
      ),
    );
  }
}

class _CreatorAvatar extends StatelessWidget {
  const _CreatorAvatar({required this.theme});
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    final portrait = CreatorProfile.portraitAssetOrUrl;
    if (portrait == null) {
      return CircleAvatar(
        radius: 36,
        backgroundColor: theme.colorScheme.surfaceContainerHighest,
        child: const Icon(Icons.person_outline, size: 32),
      );
    }

    final isNetwork = portrait.startsWith('http://') || portrait.startsWith('https://');
    return Semantics(
      image: true,
      label: CreatorProfile.name,
      child: CircleAvatar(
        radius: 36,
        backgroundColor: theme.colorScheme.surfaceContainerHighest,
        backgroundImage: isNetwork
            ? CachedNetworkImageProvider(portrait)
            : AssetImage(portrait) as ImageProvider,
      ),
    );
  }
}
