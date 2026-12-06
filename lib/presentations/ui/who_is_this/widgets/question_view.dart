// lib/presentations/ui/who_is_this/widgets/question_view.dart
// "Kim Bu?" soru ekranı: poster şeridi, ipuçları, şıklar / yazarak cevap,
// cevap sonrası açıklama kartı ve alt eylem çubuğu.
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/theme/theme_extensions.dart';
import '../../../../app/settings/settings_service.dart';
import '../../../../data/models/quiz_models.dart';
import '../../../controllers/who_is_this_controller.dart';
import '../../common/tmdb_image.dart';

class QuestionView extends StatelessWidget {
  const QuestionView({super.key, required this.controller});

  final WhoIsThisController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final q = controller.currentQuestion;
      if (q == null) return const SizedBox.shrink();

      final answered = controller.answerState.value != AnswerState.pending;
      final hints = controller.hintsUsed.value;
      final questionIndex = controller.index.value;

      return Column(
        children: [
          _Header(controller: controller),
          Expanded(
            child: SingleChildScrollView(
              key: ValueKey('scroll-$questionIndex'),
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              keyboardDismissBehavior:
                  ScrollViewKeyboardDismissBehavior.onDrag,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _PosterStrip(posters: q.posters),
                  const SizedBox(height: 14),
                  Text(
                    'Bu yapımlarla tanınan kişi kim?',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  AnimatedSize(
                    duration: appMotion(220),
                    alignment: Alignment.topCenter,
                    child: answered
                        ? _RevealCard(
                            question: q,
                            correct:
                                controller.answerState.value ==
                                AnswerState.correct,
                            points: controller.lastPoints.value,
                            given: controller.lastGiven.value,
                          )
                        : _HintsPanel(question: q, hints: hints),
                  ),
                  const SizedBox(height: 14),
                  if (!answered && q.isMultipleChoice)
                    _OptionList(controller: controller, question: q),
                  if (!answered && !q.isMultipleChoice)
                    _TypedAnswerField(
                      key: ValueKey('typed-$questionIndex'),
                      onSubmit: controller.answerTyped,
                    ),
                  if (answered && q.isMultipleChoice)
                    _OptionList(controller: controller, question: q),
                ],
              ),
            ),
          ),
          _BottomBar(controller: controller, question: q, answered: answered),
        ],
      );
    });
  }
}

// -----------------------------------------------------------------------------
// Üst bilgi: ilerleme, puan, seri
// -----------------------------------------------------------------------------

class _Header extends StatelessWidget {
  const _Header({required this.controller});

  final WhoIsThisController controller;

  @override
  Widget build(BuildContext context) {
    final app = context.appColors;
    final scheme = context.scheme;

    return Obx(() {
      final total = controller.questions.length;
      final current = controller.index.value + 1;
      final answered = controller.answerState.value != AnswerState.pending;
      final progress = total == 0
          ? 0.0
          : (controller.index.value + (answered ? 1 : 0)) / total;
      final streak = controller.streak.value;

      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
        child: Column(
          children: [
            Row(
              children: [
                Text(
                  'Soru $current/$total',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  controller.level.value.label,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const Spacer(),
                if (streak >= 2) ...[
                  _StatPill(
                    icon: Icons.local_fire_department_rounded,
                    text: '$streak',
                    bg: app.warningBg,
                    fg: app.warningFg,
                  ),
                  const SizedBox(width: 6),
                ],
                _StatPill(
                  icon: Icons.star_rounded,
                  text: '${controller.score.value}',
                  bg: app.accentBg,
                  fg: app.accentFg,
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(value: progress, minHeight: 6),
            ),
          ],
        ),
      );
    });
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({
    required this.icon,
    required this.text,
    required this.bg,
    required this.fg,
  });

  final IconData icon;
  final String text;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: fg),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Poster şeridi
// -----------------------------------------------------------------------------

class _PosterStrip extends StatelessWidget {
  const _PosterStrip({required this.posters});

  final List<QuizPoster> posters;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final poster in posters)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: _PosterTile(poster: poster),
            ),
          ),
      ],
    );
  }
}

class _PosterTile extends StatelessWidget {
  const _PosterTile({required this.poster});

  final QuizPoster poster;

  @override
  Widget build(BuildContext context) {
    final scheme = context.scheme;
    final year = poster.year?.toString() ?? '—';
    final label = poster.isTv ? '$year · Dizi' : year;

    return Column(
      children: [
        AspectRatio(
          aspectRatio: 2 / 3,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: TmdbImage(
              path: poster.posterPath,
              size: 'w342',
              icon: Icons.movie_outlined,
            ),
          ),
        ),
        const SizedBox(height: 5),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: scheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

// -----------------------------------------------------------------------------
// İpuçları paneli
// -----------------------------------------------------------------------------

class _HintsPanel extends StatelessWidget {
  const _HintsPanel({required this.question, required this.hints});

  final QuizQuestion question;
  final int hints;

  @override
  Widget build(BuildContext context) {
    final app = context.appColors;
    final scheme = context.scheme;

    if (hints == 0) return const SizedBox(width: double.infinity);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Row(
        children: [
          if (hints >= 3) ...[
            _ProfilePhoto(
              path: question.profilePath,
              size: 84,
              blurSigma: 9,
            ),
            const SizedBox(width: 14),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.badge_outlined, size: 18, color: app.infoFg),
                    const SizedBox(width: 6),
                    Text(
                      question.roleLabel,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: app.infoFg,
                      ),
                    ),
                  ],
                ),
                if (!question.isMultipleChoice && hints >= 2) ...[
                  const SizedBox(height: 8),
                  Text(
                    question.maskedName,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.5,
                      color: scheme.onSurface,
                    ),
                  ),
                ],
                if (question.isMultipleChoice && hints >= 2) ...[
                  const SizedBox(height: 6),
                  Text(
                    'Bir yanlış şık elendi',
                    style: TextStyle(
                      fontSize: 12,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfilePhoto extends StatelessWidget {
  const _ProfilePhoto({
    required this.path,
    required this.size,
    this.blurSigma = 0,
  });

  final String? path;
  final double size;
  final double blurSigma;

  @override
  Widget build(BuildContext context) {
    Widget image = TmdbImage(path: path, size: 'w185', icon: Icons.person);
    if (blurSigma > 0) {
      image = ImageFiltered(
        imageFilter: ui.ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
        child: image,
      );
    }
    return SizedBox(
      width: size,
      height: size,
      child: ClipOval(child: image),
    );
  }
}

// -----------------------------------------------------------------------------
// Şıklar
// -----------------------------------------------------------------------------

enum _OptionStatus { idle, eliminated, correct, wrong, dimmed }

class _OptionList extends StatelessWidget {
  const _OptionList({required this.controller, required this.question});

  final WhoIsThisController controller;
  final QuizQuestion question;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final answered = controller.answerState.value != AnswerState.pending;
      final selected = controller.selectedOptionId.value;
      final eliminated = controller.eliminated.toList();

      return Column(
        children: [
          for (final option in question.options)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _OptionTile(
                label: option.name,
                status: answered
                    ? (option.id == question.personId
                          ? _OptionStatus.correct
                          : (option.id == selected
                                ? _OptionStatus.wrong
                                : _OptionStatus.dimmed))
                    : (eliminated.contains(option.id)
                          ? _OptionStatus.eliminated
                          : _OptionStatus.idle),
                onTap: () => controller.answerChoice(option),
              ),
            ),
        ],
      );
    });
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.label,
    required this.status,
    required this.onTap,
  });

  final String label;
  final _OptionStatus status;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.scheme;
    final app = context.appColors;

    Color bg = scheme.surfaceContainerLow;
    Color fg = scheme.onSurface;
    Color border = scheme.outlineVariant;
    IconData? trailing;
    double opacity = 1;
    bool strike = false;

    switch (status) {
      case _OptionStatus.idle:
        break;
      case _OptionStatus.eliminated:
        opacity = 0.35;
        strike = true;
      case _OptionStatus.correct:
        bg = app.successBg;
        fg = app.successFg;
        border = app.successFg;
        trailing = Icons.check_circle_rounded;
      case _OptionStatus.wrong:
        bg = app.dangerBg;
        fg = app.dangerFg;
        border = app.dangerFg;
        trailing = Icons.cancel_rounded;
      case _OptionStatus.dimmed:
        opacity = 0.55;
    }

    final enabled = status == _OptionStatus.idle;

    return Opacity(
      opacity: opacity,
      child: Material(
        color: bg,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: enabled ? onTap : null,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: border, width: enabled ? 1 : 1.5),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: fg,
                      decoration: strike ? TextDecoration.lineThrough : null,
                    ),
                  ),
                ),
                if (trailing != null) Icon(trailing, color: fg),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Yazarak cevap (Filmolog)
// -----------------------------------------------------------------------------

class _TypedAnswerField extends StatefulWidget {
  const _TypedAnswerField({super.key, required this.onSubmit});

  final ValueChanged<String> onSubmit;

  @override
  State<_TypedAnswerField> createState() => _TypedAnswerFieldState();
}

class _TypedAnswerFieldState extends State<_TypedAnswerField> {
  final TextEditingController _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _submit() => widget.onSubmit(_text.text);

  @override
  Widget build(BuildContext context) {
    final scheme = context.scheme;

    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _text,
            autofocus: true,
            autocorrect: false,
            enableSuggestions: false,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
            decoration: InputDecoration(
              hintText: 'Kişinin adını yaz',
              filled: true,
              fillColor: scheme.surfaceContainerLow,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 16,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: scheme.outlineVariant),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: scheme.outlineVariant),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        IconButton.filled(
          tooltip: 'Cevapla',
          onPressed: _submit,
          icon: const Icon(Icons.send_rounded),
        ),
      ],
    );
  }
}

// -----------------------------------------------------------------------------
// Cevap sonrası açıklama kartı
// -----------------------------------------------------------------------------

class _RevealCard extends StatelessWidget {
  const _RevealCard({
    required this.question,
    required this.correct,
    required this.points,
    required this.given,
  });

  final QuizQuestion question;
  final bool correct;
  final int points;
  final String? given;

  @override
  Widget build(BuildContext context) {
    final app = context.appColors;
    final bg = correct ? app.successBg : app.dangerBg;
    final fg = correct ? app.successFg : app.dangerFg;

    final typedWrong =
        !correct && !question.isMultipleChoice && (given?.isNotEmpty ?? false);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          _ProfilePhoto(path: question.profilePath, size: 72),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      correct ? Icons.check_circle_rounded : Icons.cancel_rounded,
                      size: 18,
                      color: fg,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      correct ? 'Doğru! +$points puan' : 'Olmadı',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: fg,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  question.name,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: fg,
                  ),
                ),
                Text(
                  question.roleLabel,
                  style: TextStyle(fontSize: 12, color: fg),
                ),
                if (typedWrong) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Senin cevabın: $given',
                    style: TextStyle(fontSize: 12, color: fg),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Alt eylem çubuğu
// -----------------------------------------------------------------------------

class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.controller,
    required this.question,
    required this.answered,
  });

  final WhoIsThisController controller;
  final QuizQuestion question;
  final bool answered;

  @override
  Widget build(BuildContext context) {
    final scheme = context.scheme;

    return Container(
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(top: BorderSide(color: scheme.outlineVariant)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          child: answered ? _nextButton() : _hintRow(context),
        ),
      ),
    );
  }

  Widget _nextButton() {
    return SizedBox(
      width: double.infinity,
      child: FilledButton.icon(
        onPressed: controller.next,
        icon: Icon(
          controller.isLastQuestion
              ? Icons.flag_rounded
              : Icons.arrow_forward_rounded,
        ),
        label: Text(controller.isLastQuestion ? 'Sonucu gör' : 'Sonraki soru'),
      ),
    );
  }

  Widget _hintRow(BuildContext context) {
    final used = controller.hintsUsed.value;
    final left = controller.effectiveMaxHints - used;
    final penaltyPct = (WhoIsThisController.hintPenalty * 100).round();

    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: left > 0 ? controller.useHint : null,
            icon: const Icon(Icons.lightbulb_outline_rounded),
            label: Text(
              !controller.hintsEnabled
                  ? 'İpuçları kapalı (Ayarlar > Oyun)'
                  : left > 0
                  ? 'İpucu ($left) · -%$penaltyPct puan'
                  : 'İpuçları bitti',
            ),
          ),
        ),
        if (!question.isMultipleChoice) ...[
          const SizedBox(width: 8),
          TextButton(onPressed: controller.skip, child: const Text('Geç')),
        ],
      ],
    );
  }
}
