import 'package:flutter/material.dart';

import '../data/models/breed.dart';
import '../theme/tokens.dart';

/// Характеристики, темперамент и тексты породы.
///
/// Один виджет на оба экрана деталей. Разница между ними получается сама:
/// объект породы внутри `/images/search` не содержит веса и роста, поэтому
/// на деталях кота эти плитки просто не появляются — незаполненное поле
/// скрывается целиком, и «null» на экране не бывает.
///
/// Единицы измерения стоят в подписи, а не в значении: встречается и
/// диапазон `14–17`, и одиночное `1`, а «1 лет» читается как недоделка.
class BreedFacts extends StatelessWidget {
  const BreedFacts({required this.breed, super.key});

  final Breed breed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Локальные переменные, а не поля объекта: только они повышаются до
    // ненулевого типа, и восклицательный знак не нужен.
    final origin = breed.origin;
    final group = breed.breedGroup;
    final lifeSpan = breed.lifeSpanYears;
    final weight = breed.weightKg;
    final height = breed.heightCm;
    final description = breed.description;
    final history = breed.history;

    final facts = <(String, String)>[
      if (origin != null) ('Происхождение', origin),
      if (group != null) ('Группа', group),
      if (lifeSpan != null) ('Живут, лет', lifeSpan),
      if (weight != null) ('Вес, кг', weight),
      if (height != null) ('Рост, см', height),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (facts.isNotEmpty) _FactsGrid(facts: facts),
        if (breed.temperament.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xl),
          _SectionLabel('Темперамент'),
          const SizedBox(height: AppSpacing.md - 3),
          Wrap(
            spacing: AppSpacing.sm - 1,
            runSpacing: AppSpacing.sm - 1,
            children: [for (final trait in breed.temperament) _Chip(trait)],
          ),
        ],
        if (description != null) ...[
          const SizedBox(height: AppSpacing.xl),
          _SectionLabel('Описание'),
          const SizedBox(height: AppSpacing.sm + 1),
          Text(description, style: theme.textTheme.bodyMedium),
        ],
        if (history != null) ...[
          const SizedBox(height: AppSpacing.xl),
          _SectionLabel('История'),
          const SizedBox(height: AppSpacing.sm + 1),
          Text(history, style: theme.textTheme.bodyMedium),
        ],
      ],
    );
  }
}

class _FactsGrid extends StatelessWidget {
  const _FactsGrid({required this.facts});

  final List<(String, String)> facts;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // На узком экране сетка становится одной колонкой, иначе значения
        // вроде «Short/Semi-longhair» обрезались бы.
        final columns = constraints.maxWidth < 320 ? 1 : 2;
        const gap = AppSpacing.sm + 2;
        final tileWidth =
            (constraints.maxWidth - gap * (columns - 1)) / columns;

        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final (label, value) in facts)
              SizedBox(
                width: tileWidth,
                child: _FactTile(label: label, value: value),
              ),
          ],
        );
      },
    );
  }
}

class _FactTile extends StatelessWidget {
  const _FactTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = AppPalette.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg - 2,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: palette.card,
        border: Border.all(color: palette.border),
        borderRadius: BorderRadius.circular(AppRadius.tile),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: theme.textTheme.labelSmall?.copyWith(fontSize: 10),
          ),
          const SizedBox(height: AppSpacing.xs + 1),
          Text(value, style: theme.textTheme.titleSmall, maxLines: 2),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: Theme.of(context).textTheme.labelSmall?.copyWith(fontSize: 10),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppPalette.of(context).chip,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xs + 2,
        ),
        child: Text(text, style: theme.textTheme.labelMedium),
      ),
    );
  }
}
