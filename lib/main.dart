import 'package:flutter/material.dart';

import 'theme/app_theme.dart';
import 'theme/tokens.dart';

void main() {
  runApp(const CatTinderApp());
}

class CatTinderApp extends StatelessWidget {
  const CatTinderApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Кототиндер',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      // themeMode не задаём: по умолчанию ThemeMode.system, то есть тема
      // следует системной — требование С8.
      home: const _ThemeCheck(),
    );
  }
}

/// Временный экран проверки темы.
///
/// Нужен ровно для одного: увидеть обе палитры и убедиться, что вариативный
/// Inter действительно различает веса. Заменяется на `HomeShell` в разделе 4
/// чеклиста и удаляется вместе с этим комментарием.
class _ThemeCheck extends StatelessWidget {
  const _ThemeCheck();

  @override
  Widget build(BuildContext context) {
    // Обе темы показаны рядом, чтобы не зависеть от системной настройки.
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              Theme(
                data: AppTheme.light,
                child: const _PaletteBlock('Светлая'),
              ),
              Theme(data: AppTheme.dark, child: const _PaletteBlock('Тёмная')),
            ],
          ),
        ),
      ),
    );
  }
}

class _PaletteBlock extends StatelessWidget {
  const _PaletteBlock(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final palette = AppPalette.of(context);

    return ColoredBox(
      color: scheme.surface,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title.toUpperCase(), style: theme.textTheme.labelSmall),
            const SizedBox(height: AppSpacing.sm),
            Text('Кототиндер', style: theme.textTheme.titleLarge),
            const SizedBox(height: AppSpacing.lg),

            // Три веса одного размера: если вариативная ось работает,
            // строки заметно отличаются толщиной.
            Text('Regular 400 — Maine Coon', style: theme.textTheme.bodyLarge),
            Text(
              'Medium 500 — Maine Coon',
              style: theme.textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w500,
                fontVariations: const [FontVariation('wght', 500)],
              ),
            ),
            Text(
              'SemiBold 600 — Maine Coon',
              style: theme.textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w600,
                fontVariations: const [FontVariation('wght', 600)],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Карточка на фоне: в светлой теме она светлее фона, в тёмной —
            // темнее окружения. Видно, что перекрытие поверхностей сработало.
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: palette.card,
                border: Border.all(color: palette.border),
                borderRadius: BorderRadius.circular(AppRadius.card),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Карточка', style: theme.textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Короткое описание вторичным цветом.',
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      Icon(Icons.close_rounded, color: palette.skip, size: 25),
                      const SizedBox(width: AppSpacing.md),
                      Icon(Icons.favorite_rounded, color: scheme.primary),
                      const SizedBox(width: AppSpacing.md),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.xs + 2,
                        ),
                        decoration: BoxDecoration(
                          color: palette.chip,
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                        ),
                        child: Text(
                          'Adaptable',
                          style: theme.textTheme.labelMedium,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            FilledButton(onPressed: () {}, child: const Text('Повторить')),
            const SizedBox(height: AppSpacing.sm),
          ],
        ),
      ),
    );
  }
}
