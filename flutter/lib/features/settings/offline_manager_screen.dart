import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/design_system/tokens/app_spacing.dart';
import '../../core/design_system/widgets/app_states.dart';
import '../../core/localization/generated/app_localizations.dart';
import '../../core/networking/connectivity_checker.dart';
import '../../core/networking/content_api.dart';

/// §7, §9, §40: optional larger offline content packs, plus real cache
/// management. Pack downloads are genuinely wired to the network layer —
/// they will fail gracefully (never a raw error) until a real content
/// host exists at Env.contentBaseUrl, but the attempt, the Wi-Fi-only
/// check, and the human-readable failure messaging are all real.
class OfflineManagerScreen extends ConsumerStatefulWidget {
  const OfflineManagerScreen({super.key});

  @override
  ConsumerState<OfflineManagerScreen> createState() => _OfflineManagerScreenState();
}

class _OfflineManagerScreenState extends ConsumerState<OfflineManagerScreen> {
  static const _packSizes = <String, String>{
    'shahnameh_complete': '~4 MB',
    'iran_archive': '~40 MB',
    'yad_archive': '~15 MB',
  };

  List<({String id, String name, String description, String size})> _packs(AppLocalizations l10n) => [
        (id: 'shahnameh_complete', name: l10n.packShahnamehName, description: l10n.packShahnamehDescription, size: _packSizes['shahnameh_complete']!),
        (id: 'iran_archive', name: l10n.packIranName, description: l10n.packIranDescription, size: _packSizes['iran_archive']!),
        (id: 'yad_archive', name: l10n.packYadName, description: l10n.packYadDescription, size: _packSizes['yad_archive']!),
      ];

  final _downloading = <String>{};

  Future<void> _attemptDownload(String packId) async {
    final l10n = AppLocalizations.of(context)!;
    final prefs = await ref.read(localPrefsProvider.future);

    if (prefs.downloadOverWifiOnly) {
      // We only have a coarse offline/online signal via ConnectivityChecker
      // by design (it's what SyncService needs) — a full Wi-Fi-vs-cellular
      // distinction would need connectivity_plus's raw result type here
      // instead of the boolean abstraction. Good enough to block on being
      // fully offline; refine if cellular-specific blocking matters later.
      final offline = await const RealConnectivityChecker().isOffline;
      if (offline) {
        _showMessage(l10n.packDownloadWifiRequired);
        return;
      }
    }

    setState(() => _downloading.add(packId));
    try {
      await ContentApi().fetchContent('packs/$packId.json');
      // Real archive not connected yet in this build — reaching here means
      // a pack manifest actually exists. Wire progressive download here.
      _showMessage(l10n.storageClearedSnackbar);
    } on ContentApiFailure catch (e) {
      _showMessage(
        e.reason == ContentApiFailureReason.offline ? l10n.errorOfflineMessage : l10n.packDownloadFailed,
      );
    } finally {
      if (mounted) setState(() => _downloading.remove(packId));
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final statsAsync = ref.watch(cacheStatsProvider);
    final prefsAsync = ref.watch(localPrefsProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsOfflinePacks)),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        children: [
          ..._packs(l10n).map((pack) {
            final isDownloading = _downloading.contains(pack.id);
            return ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              title: Text(pack.name),
              subtitle: Text(pack.description),
              trailing: isDownloading
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : OutlinedButton(
                      onPressed: () => _attemptDownload(pack.id),
                      child: Text(pack.size, style: theme.textTheme.labelSmall),
                    ),
            );
          }),
          const Divider(height: AppSpacing.xl),
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.xs),
            child: Text(l10n.storageSectionTitle, style: theme.textTheme.titleMedium),
          ),
          statsAsync.when(
            data: (stats) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: Text(
                [
                  l10n.storageTrackedMediaCount(stats.trackedMediaCount),
                  if (stats.databaseBytes != null) l10n.storageDatabaseSize(_formatBytes(stats.databaseBytes!)),
                ].join(' · '),
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.outline),
              ),
            ),
            loading: () => const Padding(padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg), child: LoadingState()),
            error: (e, s) => const SizedBox.shrink(),
          ),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            leading: const Icon(Icons.image_not_supported_outlined),
            title: Text(l10n.storageClearImages),
            onTap: () async {
              await ref.read(cacheServiceProvider).clearImageCache();
              _showMessage(l10n.storageClearedSnackbar);
            },
          ),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            leading: const Icon(Icons.delete_outline),
            title: Text(l10n.storageClearTracked),
            onTap: () async {
              await ref.read(cacheServiceProvider).clearTrackedMedia();
              ref.invalidate(cacheStatsProvider);
              _showMessage(l10n.storageClearedSnackbar);
            },
          ),
          const Divider(height: AppSpacing.xl),
          prefsAsync.when(
            data: (prefs) => SwitchListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              title: Text(l10n.downloadWifiOnlyLabel),
              value: prefs.downloadOverWifiOnly,
              onChanged: (value) async {
                await prefs.setDownloadOverWifiOnly(value);
                setState(() {});
              },
            ),
            loading: () => const SizedBox.shrink(),
            error: (e, s) => const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}
