// lib/presentations/ui/tv_series_detail/tv_series_detail_page.dart
// Dizi detayı sayfası: film detayı sayfasıyla aynı şablon.
// - Kaydırma dinleyicisi + dinamik app bar (title opacity, katman butonu)
// - Tag'li controller deseni: her dizi kendi controller örneğini kullanır;
//   A dizisinden B dizisine geçişte B yüklenene kadar ekranda
//   CircularProgressIndicator görünür, önceki dizinin verisi gösterilmez.
// - Video kartlarına basınca uygulama içi oynatıcı sayfası açılır.
// - "Açık Sayfalar" (recents) paneline 'Dizi Detayı' olarak kaydedilir.
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../app/theme/theme_extensions.dart';
import '../../../app/utils/page_history_service.dart';
import '../../../app/settings/settings_service.dart';
import '../../../data/models/movie_detail_model.dart';
import '../../../data/models/tv_series_detail_model.dart';
import '../../controllers/tv_series_detail_controller.dart';
import '../common/error_view.dart';
import '../movie_detail/movie_detail_helpers.dart';
import '../page_stack/page_stack_sheet.dart';
import '../tv_seasons_detail/tv_season_detail_page.dart';
import 'widgets/tv_series_detail_body.dart';

class TvSeriesDetailPage extends StatefulWidget {
  const TvSeriesDetailPage({
    super.key,
    this.seriesId,
    this.onShare,
    this.onBookmark,
    this.onWatchTrailer,
    this.onOpenExternalUrl,
    this.onPersonTap,
    this.onPlayVideo,
  });

  final int? seriesId;
  final VoidCallback? onShare;
  final VoidCallback? onBookmark;

  /// Verilirse "Fragman" butonuna basınca bu callback çağrılır. Verilmezse
  /// varsayılan olarak dizideki ilk fragman oynatıcı sayfasında açılır.
  final void Function(MovieDetailResult trailer)? onWatchTrailer;
  final void Function(String url, String label)? onOpenExternalUrl;

  /// Verilirse video kartına basınca harici tarayıcı yerine bu callback
  /// çağrılır. Verilmezse varsayılan olarak oynatıcı sayfasına gidilir.
  final void Function(MovieDetailResult video)? onPlayVideo;
  final void Function(int personId, String? personName)? onPersonTap;

  @override
  State<TvSeriesDetailPage> createState() => _TvSeriesDetailPageState();
}

class _TvSeriesDetailPageState extends State<TvSeriesDetailPage> {
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _heroTitleKey = GlobalKey();

  bool _showAppBarTitle = false;
  int _selectedCreditTab = 0; // 0: Oyuncular, 1: Ekip
  int _selectedMediaTab = 0; // 0: Kareler, 1: Afiş, 2: Logo, 3: Videolar
  int _selectedProviderCountryIndex = 0;

  TvSeriesDetailController? _controller;

  /// Recents kartı ve sezon detayına geçişte kullanılan dizi adı;
  /// build sırasında yüklenen veriden doldurulur.
  String? seriesDisplayTitle;

  /// Bu sayfanın dizi id'sine ait controller'ı bulur. Controller'lar dizi
  /// başına ayrı örnek olarak (tag: tvSeriesDetail_<id>) kaydedilir; böylece
  /// A dizisinden B dizisine geçişte B'nin kendi controller'ı kullanılır.
  TvSeriesDetailController? _resolveController() {
    final found = _controller;
    if (found != null) return found;

    final id = widget.seriesId;
    if (id != null && id > 0) {
      final tag = TvSeriesDetailController.tagFor(id);
      if (Get.isRegistered<TvSeriesDetailController>(tag: tag)) {
        return Get.find<TvSeriesDetailController>(tag: tag);
      }
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);

    final id = widget.seriesId;
    if (id != null && id > 0) {
      final tag = TvSeriesDetailController.tagFor(id);
      if (Get.isRegistered<TvSeriesDetailController>(tag: tag)) {
        final controller = Get.find<TvSeriesDetailController>(tag: tag);
        _controller = controller;

        // Bu diziye ait veri henüz yoksa isteği initState içinde başlat.
        // isLoading ilk build'den önce true olur; böylece ekranda en
        // baştan itibaren CircularProgressIndicator görünür ve başka bir
        // dizinin (önceki sayfanın) verisi asla gösterilmez.
        if (controller.seriesDetail.value == null &&
            !controller.isLoading.value) {
          controller.fetchTvSeriesDetails(id);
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

  void _handlePersonTap(TvAggregateCast person) {
    final personId = person.id;
    if (personId == null) return;

    final personName = (person.name?.trim().isNotEmpty == true)
        ? person.name!.trim()
        : person.originalName?.trim();

    if (widget.onPersonTap != null) {
      widget.onPersonTap!(personId, personName);
      return;
    }

    Get.toNamed(
      '${AppRoutes.personDetail}?personId=$personId',
      arguments: {'personId': personId, 'name': personName},
    );
  }

  /// Sezon kartına basıldığında sezon detayı sayfasına gider.
  /// Dizi adı, recents kartında ve app bar başlığında kullanılması için
  /// arguments ile taşınır.
  void _handleSeasonTap(TvSeason season) {
    final id = widget.seriesId;
    final seasonNo = season.seasonNumber;
    if (id == null || id <= 0 || seasonNo == null) return;

    final seriesTitle = (seriesDisplayTitle?.trim().isNotEmpty == true)
        ? seriesDisplayTitle!.trim()
        : null;

    Get.toNamed(
      '${AppRoutes.tvSeasonDetail}?seriesId=$id&seasonNumber=$seasonNo',
      arguments: <String, Object?>{
        'seriesId': id,
        'seasonNumber': seasonNo,
        TvSeasonDetailPage.argSeriesTitle: seriesTitle,
      },
    );
  }

  /// Video kartına basıldığında oynatıcı sayfasına gider.
  /// Video listesi ve tıklanan videonun indeksi argüman olarak taşınır;
  /// oynatıcı sayfasında "Diğer Videolar" listesi bu listeden beslenir.
  void _handleVideoPlay(MovieDetailResult video, String seriesTitle) {
    if (widget.onPlayVideo != null) {
      widget.onPlayVideo!(video);
      return;
    }

    final controller = _resolveController();
    final videos =
        controller?.seriesDetail.value?.videos?.results ??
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
        'movieTitle': seriesTitle,
      },
    );
  }

  /// "Fragman" butonu: dizideki ilk Trailer tipi videoyu oynatıcıda açar.
  /// Callback verilmişse onu kullanır.
  void _handleWatchTrailer(String seriesTitle) {
    final controller = _resolveController();
    final videos =
        controller?.seriesDetail.value?.videos?.results ??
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

    _handleVideoPlay(trailers.first, seriesTitle);
  }

  /// Bu sayfayı "Açık Sayfalar" paneline kaydeder: kart başlığı = dizi adı,
  /// kart görseli = backdrop (yoksa poster).
  void _registerInHistory(TvSeriesDetailModel series, String displayTitle) {
    if (!Get.isRegistered<PageHistoryService>()) return;

    final imageUrl = (series.backdropPath?.trim().isNotEmpty == true)
        ? movieImageUrl(series.backdropPath, size: 'w780')
        : movieImageUrl(series.posterPath, size: 'w342');

    Get.find<PageHistoryService>().upsertMeta(
      context,
      title: displayTitle,
      subtitle: 'Dizi Detayı',
      imageUrl: imageUrl,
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
          title: const Text('Dizi Detayı'),
        ),
        body: const Center(child: Text('TvSeriesDetailController bulunamadı.')),
      );
    }

    return Scaffold(
      backgroundColor: context.scheme.surface,
      body: Obx(() {
        if (controller.isLoading.value &&
            controller.seriesDetail.value == null) {
          return Center(
            child: CircularProgressIndicator(color: context.scheme.primary),
          );
        }

        if (controller.errorMessage.value.isNotEmpty &&
            controller.seriesDetail.value == null) {
          return ErrorView(
            message: controller.errorMessage.value,
            icon: Icons.error_outline,
            onRetry: widget.seriesId != null
                ? () => controller.fetchTvSeriesDetails(widget.seriesId!)
                : null,
          );
        }

        final series = controller.seriesDetail.value;
        if (series == null) {
          return const Center(child: Text('Dizi detayı bulunamadı.'));
        }

        final displayTitle = (series.name?.trim().isNotEmpty == true)
            ? series.name!.trim()
            : ((series.originalName?.trim().isNotEmpty == true)
                  ? series.originalName!.trim()
                  : 'Adsız Dizi');

        // Sezon kartına basıldığında dizi adını taşımak için sakla.
        seriesDisplayTitle = displayTitle;

        // "Açık Sayfalar" kartını güncelle (build sırasında Rx'e dokunma-
        // mak için postFrame ile).
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _registerInHistory(series, displayTitle);
        });

        final videos = series.videos?.results ?? const <MovieDetailResult>[];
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
              child: TvSeriesDetailBody(
                series: series,
                videos: videos,
                displayTitle: displayTitle,
                heroTitleKey: _heroTitleKey,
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
                onPlayVideo: (video) => _handleVideoPlay(video, displayTitle),
                onPersonTap: _handlePersonTap,
                onSeasonTap: _handleSeasonTap,
              ),
            ),
            _buildDynamicAppBar(context, displayTitle),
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
