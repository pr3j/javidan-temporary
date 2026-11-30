import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../core/design_system/tokens/app_colors.dart';
import '../../core/design_system/tokens/app_motion.dart';
import '../../core/design_system/tokens/app_spacing.dart';
import '../../core/design_system/tokens/app_typography.dart';
import '../../core/design_system/widgets/app_states.dart';
import '../../core/design_system/widgets/manuscript_ornament.dart';
import '../../core/localization/generated/app_localizations.dart';

/// §12: the Shahnameh reading surface. Deliberately its own tiny theme
/// (parchment / night) independent of the app's overall light/dark mode —
/// a reader chooses their reading environment separately from their UI
/// chrome, the way a real e-reader does. The text remains the hero: no
/// ornament competes with it once reading begins.
class ShahnamehReaderScreen extends ConsumerStatefulWidget {
  const ShahnamehReaderScreen({super.key, required this.sectionId});
  final String sectionId;

  @override
  ConsumerState<ShahnamehReaderScreen> createState() => _ShahnamehReaderScreenState();
}

class _ShahnamehReaderScreenState extends ConsumerState<ShahnamehReaderScreen> {
  bool _nightMode = false;
  double _fontScale = 1.0;
  bool _justCompleted = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;
    final isPersian = locale == 'fa';
    final sectionAsync = ref.watch(shahnamehSectionByIdProvider(widget.sectionId));
    final completedAsync = ref.watch(completedSectionIdsProvider);

    final bg = _nightMode ? AppColors.nightInk : AppColors.parchment;
    final fg = _nightMode ? AppColors.nightParchmentText : AppColors.ink;
    final accent = _nightMode ? AppColors.nightGold : AppColors.burnishedGold;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        foregroundColor: fg,
        elevation: 0,
        actions: [
          IconButton(
            tooltip: _nightMode ? l10n.shahnamehParchmentMode : l10n.shahnamehNightMode,
            icon: Icon(_nightMode ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
            onPressed: () => setState(() => _nightMode = !_nightMode),
          ),
          PopupMenuButton<double>(
            icon: const Icon(Icons.text_fields),
            tooltip: l10n.settingsTextSize,
            onSelected: (v) => setState(() => _fontScale = v),
            itemBuilder: (context) => const [
              PopupMenuItem(value: 0.9, child: Text('A-')),
              PopupMenuItem(value: 1.0, child: Text('A')),
              PopupMenuItem(value: 1.2, child: Text('A+')),
              PopupMenuItem(value: 1.4, child: Text('A++')),
            ],
          ),
        ],
      ),
      body: sectionAsync.when(
        data: (section) {
          if (section == null) {
            return ContentUnavailableState(title: l10n.errorContentUnavailableTitle, message: l10n.errorContentUnavailableMessage);
          }
          final isDone = (completedAsync.valueOrNull ?? {}).contains(section.id) || _justCompleted;
          final literaryStyle = AppTypography.literary(
            TextStyle(fontSize: 19 * _fontScale, height: 1.9, color: fg),
            isPersian: isPersian,
          );

          return AnimatedSwitcher(
            duration: AppMotion.slow,
            child: SingleChildScrollView(
              key: ValueKey(section.id),
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.xxl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (section.chapter != null)
                    Text(section.chapter!.pick(locale), style: TextStyle(color: accent, letterSpacing: 0.5)),
                  const SizedBox(height: 4),
                  Text(section.title.pick(locale), style: TextStyle(fontSize: 26 * _fontScale, fontWeight: FontWeight.w600, color: fg)),
                  const SizedBox(height: AppSpacing.md),
                  const ManuscriptDivider(withMark: true),
                  const SizedBox(height: AppSpacing.xl),
                  Text(
                    section.body?.pick(locale) ?? '',
                    style: literaryStyle,
                    textAlign: isPersian ? TextAlign.right : TextAlign.left,
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  const ManuscriptDivider(withMark: true),
                  const SizedBox(height: AppSpacing.lg),
                  Center(
                    child: isDone
                        ? Column(
                            children: [
                              Text(l10n.shahnamehReadToday, style: TextStyle(color: fg, fontWeight: FontWeight.w600)),
                              const SizedBox(height: 4),
                              Text(l10n.shahnamehContinueTomorrow, style: TextStyle(color: fg.withValues(alpha: 0.6))),
                            ],
                          )
                        : OutlinedButton.icon(
                            onPressed: () async {
                              await ref.read(shahnamehRepositoryProvider).markCompleted(section.id);
                              ref.invalidate(completedSectionIdsProvider);
                              ref.invalidate(nextShahnamehSectionProvider);
                              setState(() => _justCompleted = true);
                            },
                            icon: const Icon(Icons.check, size: 16),
                            label: Text(l10n.shahnamehMarkAsRead),
                          ),
                  ),
                ],
              ),
            ),
          );
        },
        loading: () => const LoadingState(),
        error: (error, stack) => ErrorState(title: l10n.errorGenericTitle, onRetry: () => ref.invalidate(shahnamehSectionByIdProvider(widget.sectionId))),
      ),
    );
  }
}
