import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_motion.dart';
import '../../../core/design_system/tokens/app_spacing.dart';
import '../../../core/design_system/widgets/evidence_badge.dart';
import '../../../core/localization/generated/app_localizations.dart';
import '../../../shared/models/person.dart';

/// The emotional center of the home screen (§8-9). A single person,
/// presented with quiet dignity — a portrait, a name, a short line. No
/// likes, no counts, no "trending". A slow entrance fade only; never an
/// auto-scrolling carousel of names.
class TodayPersonCard extends StatefulWidget {
  const TodayPersonCard({super.key, required this.person, required this.onTap, this.reducedMotion = false});

  final Person person;
  final VoidCallback onTap;
  final bool reducedMotion;

  @override
  State<TodayPersonCard> createState() => _TodayPersonCardState();
}

class _TodayPersonCardState extends State<TodayPersonCard> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppMotion.respecting(AppMotion.crossfade, reducedMotion: widget.reducedMotion),
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final l10n = AppLocalizations.of(context)!;
    final isDark = theme.brightness == Brightness.dark;

    return FadeTransition(
      opacity: CurvedAnimation(parent: _controller, curve: AppMotion.settle),
      child: InkWell(
        onTap: widget.onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            border: Border.all(color: isDark ? AppColors.dividerDark : AppColors.divider),
            color: isDark ? AppColors.nightSurfaceRaised : Colors.white.withValues(alpha: 0.5),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                image: true,
                label: widget.person.name.pick(locale),
                child: ClipOval(
                  child: SizedBox(
                    width: 64,
                    height: 64,
                    child: (widget.person.thumbnailUrl ?? widget.person.portraitUrl) != null
                        ? CachedNetworkImage(
                            imageUrl: (widget.person.thumbnailUrl ?? widget.person.portraitUrl)!,
                            fit: BoxFit.cover,
                            memCacheWidth: (64 * MediaQuery.devicePixelRatioOf(context)).round(),
                            memCacheHeight: (64 * MediaQuery.devicePixelRatioOf(context)).round(),
                            errorWidget: (context, url, error) => _fallbackAvatar(theme),
                            placeholder: (context, url) => _fallbackAvatar(theme),
                          )
                        : _fallbackAvatar(theme),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.person.name.pick(locale), style: theme.textTheme.titleLarge),
                    if (widget.person.yearDisplay != null)
                      Text(widget.person.yearDisplay!.pick(locale), style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.outline)),
                    if (widget.person.shortDescription != null) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        widget.person.shortDescription!.pick(locale),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xs,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        EvidenceBadge(status: widget.person.evidenceStatus, dense: true),
                        Text(l10n.homeRemembered, style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.outline)),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _fallbackAvatar(ThemeData theme) => Container(
        color: theme.colorScheme.surfaceContainerHighest,
        alignment: Alignment.center,
        child: Icon(Icons.person_outline, color: theme.colorScheme.outline),
      );
}
