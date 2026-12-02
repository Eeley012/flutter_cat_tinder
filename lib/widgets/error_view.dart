import 'package:flutter/material.dart';

import '../data/app_failure.dart';
import '../theme/tokens.dart';

/// Экран ошибки: иконка, заголовок, пояснение и кнопка повтора.
///
/// Один виджет на все экраны — чтобы сбой выглядел одинаково и чтобы
/// `retry_button` существовал ровно в одном месте.
class ErrorView extends StatelessWidget {
  const ErrorView({required this.failure, required this.onRetry, super.key});

  final AppFailure failure;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 74,
              height: 74,
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(
                _icon(failure.kind),
                size: 36,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Text(
              failure.title,
              style: theme.textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              failure.message,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xl),
            // Метка нужна и как Semantics, и как Key с тем же именем.
            Semantics(
              identifier: 'retry_button',
              button: true,
              child: FilledButton.icon(
                key: const Key('retry_button'),
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded, size: 19),
                label: const Text('Повторить'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _icon(FailureKind kind) => switch (kind) {
    FailureKind.noConnection => Icons.wifi_off_rounded,
    FailureKind.timeout => Icons.hourglass_disabled_rounded,
    FailureKind.server => Icons.cloud_off_rounded,
    FailureKind.badData => Icons.help_outline_rounded,
    FailureKind.missingApiKey => Icons.key_off_rounded,
    FailureKind.rejectedApiKey => Icons.lock_outline_rounded,
  };
}
