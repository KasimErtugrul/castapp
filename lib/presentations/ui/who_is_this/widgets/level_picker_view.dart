// lib/presentations/ui/who_is_this/widgets/level_picker_view.dart
// "Kim Bu?" açılış ekranı: seviye kartları, günlük tur anahtarı, Başla.
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/theme/theme_extensions.dart';
import '../../../../data/models/quiz_models.dart';
import '../../../controllers/who_is_this_controller.dart';

class LevelPickerView extends StatelessWidget {
  const LevelPickerView({super.key, required this.controller});

  final WhoIsThisController controller;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            children: [
              Text(
                'Posterlerden kişiyi bul',
                style: textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Üç yapım gösterilir, bu yapımlarla tanınan kişiyi tahmin '
                'edersin. Seviye yükseldikçe daha az bilinen isimler çıkar. '
                'İpucu kullanırsan puanın düşer, üst üste doğrular seri '
                'bonusu kazandırır.',
                style: textTheme.bodyMedium?.copyWith(
                  color: context.scheme.onSurfaceVariant,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 16),
              for (final level in QuizLevel.values)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Obx(
                    () => _LevelCard(
                      level: level,
                      selected: controller.level.value == level,
                      best: controller.bestScoreFor(level),
                      onTap: () => controller.selectLevel(level),
                    ),
                  ),
                ),
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Obx(
                  () => SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    value: controller.daily.value,
                    onChanged: controller.setDaily,
                    title: const Text('Günlük tur'),
                    subtitle: const Text(
                      'Bugün herkese aynı 10 soru sorulur',
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                SizedBox(
                  width: double.infinity,
                  child: Obx(
                    () => FilledButton.icon(
                      onPressed: controller.start,
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: Text('${controller.level.value.label} başla'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _LevelCard extends StatelessWidget {
  const _LevelCard({
    required this.level,
    required this.selected,
    required this.best,
    required this.onTap,
  });

  final QuizLevel level;
  final bool selected;
  final int? best;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.scheme;
    final app = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return Material(
      color: selected ? scheme.primaryContainer : scheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? scheme.primary : scheme.outlineVariant,
              width: selected ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: selected ? scheme.primary : scheme.surfaceContainerHigh,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  level.icon,
                  color: selected ? scheme.onPrimary : scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          level.label,
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: selected
                                ? scheme.onPrimaryContainer
                                : scheme.onSurface,
                          ),
                        ),
                        const SizedBox(width: 8),
                        _DifficultyDots(count: level.value, selected: selected),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      level.description,
                      style: textTheme.bodySmall?.copyWith(
                        color: selected
                            ? scheme.onPrimaryContainer
                            : scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${level.basePoints} puan',
                    style: textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: selected
                          ? scheme.onPrimaryContainer
                          : scheme.onSurfaceVariant,
                    ),
                  ),
                  if (best != null) ...[
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: app.warningBg,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.emoji_events_outlined,
                              size: 12, color: app.warningFg),
                          const SizedBox(width: 3),
                          Text(
                            '$best',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: app.warningFg,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Seviye zorluğunu 4 noktadan kaç tanesinin dolu olduğuyla gösterir.
class _DifficultyDots extends StatelessWidget {
  const _DifficultyDots({required this.count, required this.selected});

  final int count;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final scheme = context.scheme;
    final on = selected ? scheme.primary : scheme.onSurfaceVariant;
    final off = scheme.outlineVariant;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 1; i <= QuizLevel.values.length; i++)
          Container(
            width: 6,
            height: 6,
            margin: const EdgeInsets.only(right: 3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: i <= count ? on : off,
            ),
          ),
      ],
    );
  }
}
