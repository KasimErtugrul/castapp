// lib/presentations/ui/tv_season_detail/tv_season_detail_page.dart
// Sezon detayı sayfası: dizi detayı sayfasıyla aynı şablon.
// - Kaydırma dinleyicisi + dinamik app bar (title opacity, katman butonu)
// - Tag'li controller deseni: her (dizi, sezon) çifti kendi controller
//   örneğini kullanır; A sezonundan B sezonuna geçişte B yüklenene kadar
//   ekranda CircularProgressIndicator görünür, önceki sezonun verisi
//   gösterilmez.
// - Video kartlarına basınca uygulama içi oynatıcı sayfası açılır.
// - "Açık Sayfalar" (recents) paneline 'Sezon Detayı' olarak kaydedilir.
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../app/theme/theme_extensions.dart';
import '../../../app/utils/page_history_service.dart';
import '../../../app/settings/settings_service.dart';
import '../../../data/models/movie_detail_model.dart';
import '../../../data/models/tv_season_detail_model.dart';
import '../../controllers/tv_season_detail_controller.dart';
import '../common/error_view.dart';
import '../movie_detail/movie_detail_helpers.dart';
import '../page_stack/page_stack_sheet.dart';
import 'widgets/tv_season_detail_body.dart';

class TvSeasonDetailPage extends StatefulWidget {
  const TvSeasonDetailPage({
    super.key,
    this.seriesId,
    this.seasonNumber,
    this.onShare,
    this.onBookmark,
    this.onWatchTrailer,
    this.onOpenExternalUrl,
    this.onPersonTap,
    this.onPlayVideo,
  });

  final int? seriesId;
  final int? seasonNumber;
  final VoidCallback? onShare;
  final VoidCallback? onBookmark;

  /// Verilirse "Fragman" butonuna basınca bu callback çağrılır. Verilmezse
  /// varsayılan olarak sezondaki ilk fragman oynatıcı sayfasında açılır.
  final void Function(MovieDetailResult trailer)? onWatchTrailer;
  final void Function(String url, String label)? onOpenExternalUrl;

  /// Verilirse video kartına basınca harici tarayıcı yerine bu callback
  /// çağrılır. Verilmezse varsayılan olarak oynatıcı sayfasına gidilir.
  final void Function(MovieDetailResult video)? onPlayVideo;
  final void Function(int personId, String? personName)? onPersonTap;

  /// Recents kartı ve app bar için dizi adı (isteğe bağlı); sezon kartına
  /// basıldığında arguments ile taşınır.
  static const String argSeriesTitle = 'seriesTitle';

  @override
  State<TvSeasonDetailPage> createState() => _TvSeasonDetailPageState();
}

class _TvSeasonDetailPageState extends State<TvSeasonDetailPage> {
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _heroTitleKey = GlobalKey();

  bool _showAppBarTitle = false;
  int _selectedCreditTab = 0; // 0: Oyuncular, 1: Ekip
  int _selectedMediaTab = 0; // 0: Kareler, 1: Afiş, 2: Logo, 3: Videolar
  int _selectedProviderCountryIndex = 0;

  TvSeasonDetailController? _controller;
  String? _seriesTitle;

  /// Bu sayfanın (dizi, sezon) çiftine ait controller'ı bulur. Controller'lar
  /// çift başına ayrı örnek olarak (tag: tvSeasonDetail_<id>_s<num>) kaydedilir.
  TvSeasonDetailController? _resolveController() {
    final found = _controller;
    if (found != null) return found;

    final id = widget.seriesId;
    final num = widget.seasonNumber;
    if (id != null && id > 0 && num != null) {
      final tag = TvSeasonDetailController.tagFor(id, num);
      if (Get.isRegistered<TvSeasonDetailController>(tag: tag)) {
        return Get.find<TvSeasonDetailController>(tag: tag);
      }
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);

    final args = Get.arguments;
    if (args is Map) {
      final t = args[TvSeasonDetailPage.argSeriesTitle];
      if (t is String && t.trim().isNotEmpty) _seriesTitle = t.trim();
    }

    final id = widget.seriesId;
    final num = widget.seasonNumber;
    if (id != null && id > 0 && num != null) {
      final tag = TvSeasonDetailController.tagFor(id, num);
      if (Get.isRegistered<TvSeasonDetailController>(tag: tag)) {
        final controller = Get.find<TvSeasonDetailController>(tag: tag);
        _controller = controller;

        // Bu sezona ait veri henüz yoksa isteği initState içinde başlat.
        // isLoading ilk build'den önce true olur; böylece ekranda en
        // baştan itibaren CircularProgressIndicator görünür ve başka bir
        // sezonun (önceki sayfanın) verisi asla gösterilmez.
        if (controller.seasonDetail.value == null &&
            !controller.isLoading.value) {
          controller.fetchTvSeasonDetails(id, num);
        }
      }
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    final titleContext = _heroTitleKey.currentContext;
    if (titleContext == null) return;

    final box = titleContext.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;

    final topThreshold = MediaQuery.paddingOf(context).top + kToolbarHeight;
    final titleBottomY = box.localToGlobal(Offset.zero).dy + box.size.height;
    final shouldShow = titleBottomY < topThreshold;

    if (shouldShow != _showAppBarTitle && mounted) {
      setState(() => _showAppBarTitle = shouldShow);
    }
  }

  void _handlePersonTap(int personId, String? personName) {
    if (widget.onPersonTap != null) {
      widget.onPersonTap!(personId, personName);
      return;
    }

    Get.toNamed(
      '${AppRoutes.personDetail}?personId=$personId',
      arguments: {'personId': personId, 'name': personName},
    );
  }

  /// Video kartına basıldığında oynatıcı sayfasına gider.
  void _handleVideoPlay(MovieDetailResult video, String displayTitle) {
    if (widget.onPlayVideo != null) {
      widget.onPlayVideo!(video);
      return;
    }

    final controller = _resolveController();
    final videos = controller?.seasonDetail.value?.videos?.results ??
        const <MovieDetailResult>[];
    var index = videos.indexWhere(
      (v) => v.key != null && v.key == video.key && v.site == video.site,
    );
    if (index < 0) index = 0;

    Get.toNamed(
      AppRoutes.videoPlayer,
      arguments: <String, Object?>{
        'videos': videos,
        'initialIndex': index,
        'movieTitle': displayTitle,
      },
    );
  }

  /// "Fragman" butonu: sezondaki ilk Trailer tipi videoyu oynatıcıda açar.
  void _handleWatchTrailer(String displayTitle) {
    final controller = _resolveController();
    final videos = controller?.seasonDetail.value?.videos?.results ??
        const <MovieDetailResult>[];
    final trailers = videos
        .where(
          (v) =>
              v.site?.toLowerCase() == 'youtube' &&
              v.key != null &&
              v.key!.trim().isNotEmpty &&
              (v.type?.toLowerCase() == 'trailer' ||
               v.type?.toLowerCase() == 'teaser'),
        )
        .toList();

    if (trailers.isEmpty) return;

    if (widget.onWatchTrailer != null) {
      widget.onWatchTrailer!(trailers.first);
      return;
    }

    _handleVideoPlay(trailers.first, displayTitle);
  }

  /// Bu sayfayı "Açık Sayfalar" paneline kaydeder: kart başlığı =
  /// "Dizi Adı · Sezon Adı", kart görseli = sezon posteri.
  void _registerInHistory(TvSeasonDetailModel season, String cardTitle) {
    if (!Get.isRegistered<PageHistoryService>()) return;

    Get.find<PageHistoryService>().upsertMeta(
      context,
      title: cardTitle,
      subtitle: 'Sezon Detayı',
      imageUrl: movieImageUrl(season.posterPath, size: 'w342'),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = _resolveController();

    if (controller == null) {
      return Scaffold(
        backgroundColor: context.scheme.surface,
        appBar: AppBar(
          backgroundColor: context.scheme.surface,
          surfaceTintColor: Colors.transparent,
          title: const Text('Sezon Detayı'),
        ),
        body: const Center(child: Text('TvSeasonDetailController bulunamadı.')),
      );
    }

    return Scaffold(
      backgroundColor: context.scheme.surface,
      body: Obx(() {
        if (controller.isLoading.value &&
            controller.seasonDetail.value == null) {
          return Center(
            child: CircularProgressIndicator(color: context.scheme.primary),
          );
        }

        if (controller.errorMessage.value.isNotEmpty &&
            controller.seasonDetail.value == null) {
          return ErrorView(
            message: controller.errorMessage.value,
            icon: Icons.error_outline,
            onRetry: (widget.seriesId != null && widget.seasonNumber != null)
                ? () => controller.fetchTvSeasonDetails(
                    widget.seriesId!,
                    widget.seasonNumber!,
                  )
                : null,
          );
        }

        final season = controller.seasonDetail.value;
        if (season == null) {
          return const Center(child: Text('Sezon detayı bulunamadı.'));
        }

        final seasonNo = season.seasonNumber ?? widget.seasonNumber ?? 0;
        final displayTitle = (season.name?.trim().isNotEmpty == true)
            ? season.name!.trim()
            : (seasonNo == 0 ? 'Özel Bölümler' : '$seasonNo. Sezon');

        final appBarTitle = (_seriesTitle != null)
            ? '$_seriesTitle · $displayTitle'
            : displayTitle;
        final cardTitle = appBarTitle;

        // "Açık Sayfalar" kartını güncelle (build sırasında Rx'e dokunma-
        // mak için postFrame ile).
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _registerInHistory(season, cardTitle);
        });

        final videos = season.videos?.results ?? const <MovieDetailResult>[];
        final hasTrailer = videos.any(
          (v) =>
              v.site?.toLowerCase() == 'youtube' &&
              v.key != null &&
              v.key!.trim().isNotEmpty &&
              (v.type?.toLowerCase() == 'trailer' ||
               v.type?.toLowerCase() == 'teaser'),
        );

        return Stack(
          children: [
            SingleChildScrollView(
              controller: _scrollController,
              padding: const EdgeInsets.only(bottom: 32),
              child: TvSeasonDetailBody(
                season: season,
                videos: videos,
                displayTitle: displayTitle,
                heroTitleKey: _heroTitleKey,
                seriesId: widget.seriesId,
                selectedCreditTab: _selectedCreditTab,
                selectedMediaTab: _selectedMediaTab,
                selectedProviderCountryIndex: _selectedProviderCountryIndex,
                onCreditTabChanged: (idx) =>
                    setState(() => _selectedCreditTab = idx),
                onMediaTabChanged: (idx) =>
                    setState(() => _selectedMediaTab = idx),
                onProviderCountryChanged: (idx) =>
                    setState(() => _selectedProviderCountryIndex = idx),
                onWatchTrailer: hasTrailer
                    ? () => _handleWatchTrailer(displayTitle)
                    : null,
                onOpenExternalUrl: widget.onOpenExternalUrl,
                onPlayVideo: (video) => _handleVideoPlay(video, cardTitle),
                onPersonTap: _handlePersonTap,
              ),
            ),
            _buildDynamicAppBar(context, appBarTitle),
          ],
        );
      }),
    );
  }

  Widget _buildDynamicAppBar(BuildContext context, String title) {
    final topPadding = MediaQuery.paddingOf(context).top;
    final showSolidBar = _showAppBarTitle;

    return AnimatedContainer(
      duration: appMotion(150),
      curve: Curves.easeOut,
      padding: EdgeInsets.only(top: topPadding, left: 16, right: 16, bottom: 8),
      decoration: BoxDecoration(
        color: showSolidBar
            ? context.scheme.surface.withValues(alpha: 0.97)
            : Colors.transparent,
        border: Border(
          bottom: BorderSide(
            color: showSolidBar
                ? context.scheme.outlineVariant.withValues(alpha: 0.55)
                : Colors.transparent,
          ),
        ),
        boxShadow: showSolidBar
            ? const [
                BoxShadow(
                  color: Color(0x12000000),
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ]
            : const [],
      ),
      child: SizedBox(
        height: kToolbarHeight - 8,
        child: Row(
          children: [
            _HeaderIconButton(
              icon: Icons.arrow_back,
              tooltip: 'Geri dön',
              solidBg: showSolidBar,
              onTap: () => Navigator.of(context).maybePop(),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: AnimatedOpacity(
                opacity: showSolidBar ? 1.0 : 0.0,
                duration: appMotion(150),
                curve: Curves.easeOut,
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: context.scheme.onSurface,
                  ),
                ),
              ),
            ),
            _HeaderIconButton(
              icon: Icons.layers_outlined,
              tooltip: 'Açık sayfalar',
              solidBg: showSolidBar,
              onTap: () => showOpenPagesSheet(context),
            ),
            if (widget.onBookmark != null) ...[
              const SizedBox(width: 8),
              _HeaderIconButton(
                icon: Icons.bookmark_border,
                tooltip: 'Kaydet',
                solidBg: showSolidBar,
                onTap: widget.onBookmark!,
              ),
            ],
            if (widget.onShare != null) ...[
              const SizedBox(width: 8),
              _HeaderIconButton(
                icon: Icons.share,
                tooltip: 'Paylaş',
                solidBg: showSolidBar,
                onTap: widget.onShare!,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Dinamik app bar içindeki yuvarlak ikon butonu.
class _HeaderIconButton extends StatelessWidget {
  const _HeaderIconButton({
    required this.icon,
    required this.tooltip,
    required this.solidBg,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final bool solidBg;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: solidBg
          ? context.scheme.surfaceContainer
          : context.scheme.surfaceContainerLowest.withValues(alpha: 0.90),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Tooltip(
          message: tooltip,
          child: SizedBox(
            width: 40,
            height: 40,
            child: Icon(icon, size: 20, color: context.scheme.onSurface),
          ),
        ),
      ),
    );
  }
}
