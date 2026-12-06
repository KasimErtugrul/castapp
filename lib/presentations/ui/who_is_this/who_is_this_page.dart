// lib/presentations/ui/who_is_this/who_is_this_page.dart
// "Kim Bu?" oyunu: poster ipuçlarından kişiyi tahmin et.
// Ana sayfadaki app bar butonuyla açılır. Faz akışı:
//   seviye seç -> yükleniyor -> sorular -> tur sonu (veya hata)
// App bar'daki katman butonu "Açık Sayfalar" (recents) panelini açar.
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/theme_extensions.dart';
import '../../../app/utils/page_history_service.dart';
import '../../../app/settings/settings_service.dart';
import '../../controllers/who_is_this_controller.dart';
import '../common/error_view.dart';
import '../page_stack/page_stack_sheet.dart';
import 'widgets/level_picker_view.dart';
import 'widgets/question_view.dart';
import 'widgets/round_result_view.dart';

class WhoIsThisPage extends StatefulWidget {
  const WhoIsThisPage({super.key});

  @override
  State<WhoIsThisPage> createState() => _WhoIsThisPageState();
}

class _WhoIsThisPageState extends State<WhoIsThisPage> {
  late final WhoIsThisController _controller =
      Get.find<WhoIsThisController>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !Get.isRegistered<PageHistoryService>()) return;
      Get.find<PageHistoryService>().upsertMeta(
        context,
        title: 'Kim Bu?',
        subtitle: 'Film Oyunu',
      );
    });
  }

  /// Tur sürerken geri tuşu / geri oku onay ister (ilerleme kaybolur).
  Future<void> _confirmExit() async {
    final leave = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Oyundan çıkılsın mı?'),
        content: const Text('Bu turdaki ilerlemen kaybolur.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Devam et'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Çık'),
          ),
        ],
      ),
    );
    if (leave == true && mounted) Get.back();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final phase = _controller.phase.value;
      final inGame = phase == QuizPhase.playing;

      return PopScope(
        canPop: !inGame,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop && inGame) _confirmExit();
        },
        child: Scaffold(
          backgroundColor: context.scheme.surface,
          appBar: AppBar(
            backgroundColor: context.scheme.surface,
            surfaceTintColor: Colors.transparent,
            title: const Text('Kim Bu?'),
            actions: [
              IconButton(
                icon: const Icon(Icons.layers_outlined),
                tooltip: 'Açık sayfalar',
                onPressed: () => showOpenPagesSheet(context),
              ),
            ],
          ),
          // Alt güvenli alanı her faz kendi yönetir (alt çubuk / liste dolgusu).
          body: AnimatedSwitcher(
            duration: appMotion(220),
            child: _buildPhase(phase),
          ),
        ),
      );
    });
  }

  Widget _buildPhase(QuizPhase phase) {
    switch (phase) {
      case QuizPhase.picking:
        return LevelPickerView(
          key: const ValueKey('picking'),
          controller: _controller,
        );
      case QuizPhase.loading:
        return const Center(
          key: ValueKey('loading'),
          child: CircularProgressIndicator(),
        );
      case QuizPhase.playing:
        return QuestionView(
          key: const ValueKey('playing'),
          controller: _controller,
        );
      case QuizPhase.finished:
        return RoundResultView(
          key: const ValueKey('finished'),
          controller: _controller,
        );
      case QuizPhase.error:
        return ErrorView(
          key: const ValueKey('error'),
          message: _controller.errorMessage.value,
          icon: Icons.wifi_off_rounded,
          onRetry: _controller.start,
        );
    }
  }
}
