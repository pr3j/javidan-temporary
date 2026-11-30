import 'package:flutter/material.dart';
import '../tokens/app_spacing.dart';
import 'manuscript_ornament.dart';

/// Reusable, designed states (§39). No screen should ever show a raw
/// exception, an HTTP status code, or a stack trace to the person using
/// the app. Every failure mode gets a calm, human sentence and — where
/// possible — a way forward.
class _CenteredState extends StatelessWidget {
  const _CenteredState({
    required this.icon,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 34, color: theme.colorScheme.outline),
            const SizedBox(height: AppSpacing.md),
            const SizedBox(width: 40, child: ManuscriptDivider()),
            const SizedBox(height: AppSpacing.md),
            Text(title, style: theme.textTheme.titleMedium, textAlign: TextAlign.center),
            if (message != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                message!,
                style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.outline),
                textAlign: TextAlign.center,
              ),
            ],
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: AppSpacing.lg),
              OutlinedButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}

class LoadingState extends StatelessWidget {
  const LoadingState({super.key, this.message});
  final String? message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          if (message != null) ...[
            const SizedBox(height: AppSpacing.md),
            Text(message!, style: Theme.of(context).textTheme.bodySmall),
          ],
        ],
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.title, this.message, this.actionLabel, this.onAction});
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => _CenteredState(
        icon: Icons.auto_stories_outlined,
        title: title,
        message: message,
        actionLabel: actionLabel,
        onAction: onAction,
      );
}

class OfflineState extends StatelessWidget {
  const OfflineState({super.key, required this.title, this.message, this.onRetry});
  final String title;
  final String? message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => _CenteredState(
        icon: Icons.cloud_off_outlined,
        title: title,
        message: message,
        actionLabel: onRetry != null ? 'Retry' : null,
        onAction: onRetry,
      );
}

class ErrorState extends StatelessWidget {
  const ErrorState({super.key, required this.title, this.message, this.onRetry});
  final String title;
  final String? message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => _CenteredState(
        icon: Icons.error_outline,
        title: title,
        message: message,
        actionLabel: onRetry != null ? 'Try again' : null,
        onAction: onRetry,
      );
}

class ContentUnavailableState extends StatelessWidget {
  const ContentUnavailableState({super.key, required this.title, this.message});
  final String title;
  final String? message;

  @override
  Widget build(BuildContext context) => _CenteredState(
        icon: Icons.inventory_2_outlined,
        title: title,
        message: message,
      );
}

class UpdateAvailableBanner extends StatelessWidget {
  const UpdateAvailableBanner({super.key, required this.message, required this.onUpdate});
  final String message;
  final VoidCallback onUpdate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: theme.colorScheme.secondary.withValues(alpha: 0.12),
      child: InkWell(
        onTap: onUpdate,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
          child: Row(
            children: [
              Icon(Icons.auto_stories_outlined, size: 16, color: theme.colorScheme.secondary),
              const SizedBox(width: AppSpacing.xs),
              Expanded(child: Text(message, style: theme.textTheme.labelMedium)),
              Icon(Icons.chevron_right, size: 16, color: theme.colorScheme.outline),
            ],
          ),
        ),
      ),
    );
  }
}
