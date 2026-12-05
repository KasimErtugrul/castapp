// lib/presentations/ui/trending_persons/trending_persons_page.dart
// "Tümünü Gör" trend kişiler sayfası: TMDB trending/person uçlarını
// günlük/haftalık pencereyle sonsuz kaydırmalı sayfalar halinde listeler.
// Ana sayfadaki "Trend Oyuncular" bölümünün sağındaki sağ ok ile açılır;
// seçili pencere rota parametresiyle (?timeWindow=day|week) taşınır.
// App bar'daki katman butonu "Açık Sayfalar" (recents) panelini açar.
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/theme_extensions.dart';
import '../../../app/utils/page_history_service.dart';
import '../../controllers/trending_persons_controller.dart';
import '../../controllers/trending_persons_list_controller.dart';
import '../common/error_view.dart';
import '../movie_detail/movie_detail_helpers.dart';
import '../page_stack/page_stack_sheet.dart';
import 'widgets/trending_person_list_tile.dart';

class TrendingPersonsPage extends StatefulWidget {
  const TrendingPersonsPage({super.key, this.timeWindow});

  /// "day" | "week". Rota parametresiyle de normalize edilir.
  final String? timeWindow;

  @override
  State<TrendingPersonsPage> createState() => _TrendingPersonsPageState();
}

class _TrendingPersonsPageState extends State<TrendingPersonsPage> {
  final ScrollController _scrollController = ScrollController();

  TrendingPersonsListController? _controller;
  late String _timeWindow =
      widget.timeWindow == TrendingPersonsController.windowWeek
      ? TrendingPersonsController.windowWeek
      : TrendingPersonsController.windowDay;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _resolveController();
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _resolveController() {
    final tag = TrendingPersonsListController.tagFor(_timeWindow);
    if (Get.isRegistered<TrendingPersonsListController>(tag: tag)) {
      _controller = Get.find<TrendingPersonsListController>(tag: tag);
      // Veri henüz yoksa (yeni pencere) ilk sayfayı çeker.
      if (_controller!.persons.isEmpty && !_controller!.isLoading.value) {
        _controller!.start();
      }
    }
  }

  /// Liste sonuna ~600px kalınca bir sonraki sayfayı tetikler.
  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.maxScrollExtent - position.pixels < 600) {
      _controller?.loadNextPage();
    }
  }

  /// Bu sayfayı "Açık Sayfalar" paneline kaydeder: kart başlığı = pencere
  /// başlığı, kart görseli = ilk kişinin profili.
  void _registerInHistory() {
    if (!Get.isRegistered<PageHistoryService>()) return;

    final controller = _controller;
    final firstProfile = controller?.persons.isNotEmpty == true
        ? movieImageUrl(controller!.persons.first.profilePath, size: 'w185')
        : null;

    Get.find<PageHistoryService>().upsertMeta(
      context,
      title: TrendingPersonsController.titleFor(_timeWindow),
      subtitle: 'Trend Oyuncular',
      imageUrl: firstProfile,
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;

    if (controller == null) {
      return Scaffold(
        backgroundColor: context.scheme.surface,
        appBar: AppBar(
          backgroundColor: context.scheme.surface,
          surfaceTintColor: Colors.transparent,
          title: Text(TrendingPersonsController.titleFor(_timeWindow)),
        ),
        body: const Center(
          child: Text('TrendingPersonsListController bulunamadı.'),
        ),
      );
    }

    return Scaffold(
      backgroundColor: context.scheme.surface,
      appBar: AppBar(
        backgroundColor: context.scheme.surface,
        surfaceTintColor: Colors.transparent,
        title: Text(
          TrendingPersonsController.titleFor(_timeWindow),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.layers_outlined),
            tooltip: 'Açık sayfalar',
            onPressed: () => showOpenPagesSheet(context),
          ),
        ],
      ),
      body: Obx(() => _buildBody(context, controller)),
    );
  }

  Widget _buildBody(
    BuildContext context,
    TrendingPersonsListController controller,
  ) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (controller.persons.isNotEmpty) _registerInHistory();
    });

    if (controller.isLoading.value && controller.persons.isEmpty) {
      return Center(
        child: CircularProgressIndicator(color: context.scheme.primary),
      );
    }

    if (controller.errorMessage.value.isNotEmpty &&
        controller.persons.isEmpty) {
      return ErrorView(
        message: controller.errorMessage.value,
        icon: Icons.error_outline,
        onRetry: controller.retryStart,
      );
    }

    if (controller.persons.isEmpty) {
      return const Center(child: Text('Trend kişi bulunamadı.'));
    }

    final persons = controller.persons;

    return RefreshIndicator(
      color: context.scheme.primary,
      onRefresh: controller.refresh,
      child: ListView.separated(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(14),
        itemCount: persons.length + 1,
        separatorBuilder: (_, _) => const SizedBox(height: 4),
        itemBuilder: (context, index) {
          if (index >= persons.length) return _buildFooter(controller);
          return TrendingPersonListTile(person: persons[index]);
        },
      ),
    );
  }

  /// Liste sonu: sayfa yükleniyor / "bitti" bilgisi.
  Widget _buildFooter(TrendingPersonsListController controller) {
    if (controller.isLoadingMore.value) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 18),
        child: Center(child: CircularProgressIndicator(strokeWidth: 2.2)),
      );
    }

    if (!controller.hasMore.value) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 18),
        child: Center(
          child: Text(
            'Tüm trend kişiler gösterildi (${controller.persons.length} kişi)',
            style: TextStyle(
              fontSize: 12,
              color: context.scheme.onSurfaceVariant,
            ),
          ),
        ),
      );
    }

    // Sonraki sayfayı tetiklemek için kullanıcı biraz daha kaydırsın.
    return const SizedBox(height: 24);
  }
}
