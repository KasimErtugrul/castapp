// lib/presentations/ui/who_is_this/widgets/round_result_view.dart
// Tur sonu: skor, istatistikler, seviye önerisi, cevap özeti ve eylemler.
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/theme/theme_extensions.dart';
import '../../../controllers/who_is_this_controller.dart';
import '../../common/tmdb_image.dart';

class RoundResultView extends StatelessWidget {
  const RoundResultView({super.key, required this.controller});

  final WhoIsThisController controller;

  static String _headline(double accuracy) {
    if (accuracy >= 0.9) return 'Muhteşem!';
    if (accuracy >= 0.7) return 'Harika iş!';
    if (accuracy >= 0.4) return 'Fena değil';
    return 'Isınma turuydu';
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final scheme = context.scheme;
      final app = context.appColors;
      final textTheme = Theme.of(context).textTheme;

      final total = controller.questions.length;
      final correct = controller.correctCount;
      final advice = controller.advice;
      final suggested = advice?.suggested;
      final isDaily = controller.daily.value;

      return ListView(
        padding: EdgeInsets.fromLTRB(
          16,
          8,
          16,
          24 + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 16),
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                Text(
                  _headline(controller.accuracy),
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: scheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${controller.score.value}',
                  style: textTheme.displayMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                    color: scheme.onPrimaryContainer,
                    height: 1.05,
                  ),
                ),
                Text(
                  '${controller.level.value.label} · puan',
                  style: textTheme.labelLarge?.copyWith(
                    color: scheme.onPrimaryContainer,
                  ),
                ),
                if (controller.newBest.value) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: app.warningBg,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.emoji_events_rounded,
                          size: 16,
                          color: app.warningFg,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Yeni rekor!',
                          style: TextStyle(
                            fontSize: 13,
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
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _Stat(
                  icon: Icons.check_circle_outline_rounded,
                  value: '$correct/$total',
                  label: 'Doğru',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _Stat(
                  icon: Icons.local_fire_department_outlined,
                  value: '${controller.bestStreak.value}',
                  label: 'En uzun seri',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _Stat(
                  icon: Icons.lightbulb_outline_rounded,
                  value: '${controller.totalHintsUsed}',
                  label: 'İpucu',
                ),
              ),
            ],
          ),
          if (advice != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: app.infoBg,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Icon(Icons.trending_up_rounded, color: app.infoFg),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      advice.message,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: app.infoFg,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 18),
          Text(
            'Cevapların',
            style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          for (final record in controller.history) _AnswerRow(record: record),
          const SizedBox(height: 16),
          if (suggested != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: FilledButton.icon(
                onPressed: () => controller.playLevel(suggested),
                icon: Icon(suggested.icon),
                label: Text('${suggested.label} seviyesini oyna'),
              ),
            ),
          FilledButton.tonalIcon(
            onPressed: controller.playAgain,
            icon: const Icon(Icons.replay_rounded),
            label: Text(
              isDaily ? 'Serbest turda oyna' : 'Tekrar oyna',
            ),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: controller.backToPicker,
            icon: const Icon(Icons.tune_rounded),
            label: const Text('Seviye değiştir'),
          ),
        ],
      );
    });
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.icon, required this.value, required this.label});

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = context.scheme;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        children: [
          Icon(icon, size: 20, color: scheme.primary),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11, color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _AnswerRow extends StatelessWidget {
  const _AnswerRow({required this.record});

  final QuizAnswerRecord record;

  @override
  Widget build(BuildContext context) {
    final app = context.appColors;
    final scheme = context.scheme;
    final fg = record.correct ? app.successFg : app.dangerFg;
    final q = record.question;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          SizedBox(
            width: 40,
            height: 40,
            child: ClipOval(
              child: TmdbImage(
                path: q.profilePath,
                size: 'w185',
                icon: Icons.person,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  q.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  record.hints > 0
                      ? '${q.roleLabel} · ${record.hints} ipucu'
                      : q.roleLabel,
                  style: TextStyle(
                    fontSize: 12,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            record.correct ? Icons.check_circle_rounded : Icons.cancel_rounded,
            color: fg,
            size: 20,
          ),
          const SizedBox(width: 6),
          SizedBox(
            width: 34,
            child: Text(
              record.correct ? '+${record.points}' : '0',
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: fg,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
