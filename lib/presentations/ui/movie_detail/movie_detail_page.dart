// lib/presentations/ui/movie_detail/movie_detail_page.dart
// Film detayı sayfası: kaydırma dinleyicisi, dinamik app bar ve gövde.
// Video kartlarına basınca uygulama içi oynatıcı sayfası açılır.
// "Seriyi Gör"e basınca film serisi (koleksiyon) sayfası açılır.
// App bar'daki katman butonu "Açık Sayfalar" (recents) panelini açar.
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../app/theme/theme_extensions.dart';
import '../../../app/utils/page_history_service.dart';
import '../../../app/settings/settings_service.dart';
import '../../../data/models/movie_detail_model.dart';
import '../../controllers/movie_detail_controller.dart';
import '../common/error_view.dart';
import '../page_stack/page_stack_sheet.dart';
import 'movie_detail_helpers.dart';
import 'widgets/movie_detail_body.dart';

class MovieDetailPage extends StatefulWidget {
  const MovieDetailPage({
    super.key,
    this.movieId,
    this.onShare,
    this.onBookmark,
    this.onWatchTrailer,
    this.onExploreCollection,
    this.onOpenExternalUrl,
    this.onPersonTap,
    this.onPlayVideo,
  });

  final int? movieId;
  final VoidCallback? onShare;
  final VoidCallback? onBookmark;
  final VoidCallback? onWatchTrailer;

  /// Verilirse "Seriyi Gör"e basınca bu callback çağrılır. Verilmezse
  /// varsayılan olarak film serisi (koleksiyon) sayfasına gidilir.
  final void Function(int collectionId, String? collectionName)?
  onExploreCollection;
  final void Function(String url, String label)? onOpenExternalUrl;

  /// Verilirse video kartına basınca harici tarayıcı yerine bu callback
  /// çağrılır. Verilmezse varsayılan olarak oynatıcı sayfasına gidilir.
  final void Function(MovieDetailResult video)? onPlayVideo;
  final void Function(int personId, String? personName)? onPersonTap;

  @override
  State<MovieDetailPage> createState() => _MovieDetailPageState();
}

class _MovieDetailPageState extends State<MovieDetailPage> {
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _heroTitleKey = GlobalKey();

  bool _showAppBarTitle = false;
  int _selectedCreditTab = 0; // 0: Oyuncular, 1: Ekip
  int _selectedMediaTab = 0; // 0: Kareler, 1: Afiş, 2: Logo, 3: Videolar
  int _selectedReleaseCountryIndex = 0;

  MovieDetailController? _controller;

  /// Bu sayfanın film id'sine ait controller'ı bulur. Controller'lar film
  /// başına ayrı örnek olarak (tag: movieDetail_-id- kaydedilir; böylece
  /// A filminden B filmine geçişte B'nin kendi controller'ı kullanılır.
  MovieDetailController? _resolveController() {
    final found = _controller;
    if (found != null) return found;

    final id = widget.movieId;
    if (id != null && id > 0) {
      final tag = MovieDetailController.tagFor(id);
      if (Get.isRegistered<MovieDetailController>(tag: tag)) {
        return Get.find<MovieDetailController>(tag: tag);
      }
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);

    final id = widget.movieId;
    if (id != null && id > 0) {
      final tag = MovieDetailController.tagFor(id);
      if (Get.isRegistered<MovieDetailController>(tag: tag)) {
        final controller = Get.find<MovieDetailController>(tag: tag);
        _controller = controller;

        // Bu filme ait veri henüz yoksa isteği initState içinde başlat.
        // isLoading ilk build'den önce true olur; böylece ekranda en
        // baştan itibaren CircularProgressIndicator görünür ve başka bir
        // filmin (önceki sayfanın) verisi asla gösterilmez.
        if (controller.movieDetail.value == null &&
            !controller.isLoading.value) {
          controller.fetchMovieDetails(id);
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

  void _handlePersonTap(Cast person) {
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

  /// "Seriyi Gör"e basıldığında film serisi (koleksiyon) sayfasına gider.
  /// Koleksiyon id + ad taşınır; hangi filmden gelindiği de argümanla
  /// gider ki seri sayfasında o film "BU FİLM" rozetiyle vurgulansın.
  void _handleExploreCollection(int collectionId, String? collectionName) {
    if (widget.onExploreCollection != null) {
      widget.onExploreCollection!(collectionId, collectionName);
      return;
    }

    Get.toNamed(
      '${AppRoutes.movieCollection}?collectionId=$collectionId',
      arguments: <String, Object?>{
        'collectionId': collectionId,
        'name': collectionName,
        'fromMovieId': widget.movieId,
      },
    );
  }

  /// "Analiz Yap"a basıldığında psikoteknik analiz sayfasına gider.
  /// Film modeli argümanla taşınır; analiz sayfası tekrar TMDB isteği atmaz.
  void _handleAnalyze(MovieDetailModel movie) {
    final id = movie.id;
    if (id == null || id <= 0) return;

    Get.toNamed(
      '${AppRoutes.movieAnalysis}?movieId=$id',
      arguments: <String, Object?>{'movie': movie},
    );
  }

  /// Video kartına basıldığında oynatıcı sayfasına gider.
  /// Video listesi ve tıklanan videonun indeksi argüman olarak taşınır;
  /// oynatıcı sayfasında "Diğer Videolar" listesi bu listeden beslenir.
  void _handleVideoPlay(
    MovieDetailController controller,
    MovieDetailResult video,
    String movieTitle,
  ) {
    if (widget.onPlayVideo != null) {
      widget.onPlayVideo!(video);
      return;
    }

    final videos = controller.combinedVideos;
    var index = videos.indexWhere(
      (v) => v.key != null && v.key == video.key && v.site == video.site,
    );
    if (index < 0) index = 0;

    Get.toNamed(
      AppRoutes.videoPlayer,
      arguments: <String, Object?>{
        'videos': videos,
        'initialIndex': index,
        'movieTitle': movieTitle,
      },
    );
  }

  /// Bu sayfayı "Açık Sayfalar" paneline kaydeder: kart başlığı = film adı,
  /// kart görseli = backdrop (yoksa poster).
  void _registerInHistory(MovieDetailModel movie, String displayTitle) {
    if (!Get.isRegistered<PageHistoryService>()) return;

    final imageUrl = (movie.backdropPath?.trim().isNotEmpty == true)
        ? movieImageUrl(movie.backdropPath, size: 'w780')
        : movieImageUrl(movie.posterPath, size: 'w342');

    Get.find<PageHistoryService>().upsertMeta(
      context,
      title: displayTitle,
      subtitle: 'Film Detayı',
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
          title: const Text('Film Detayı'),
        ),
        body: const Center(child: Text('MovieDetailController bulunamadı.')),
      );
    }

    return Scaffold(
      backgroundColor: context.scheme.surface,
      body: Obx(() {
        if (controller.isLoading.value &&
            controller.movieDetail.value == null) {
          return Center(
            child: CircularProgressIndicator(color: context.scheme.primary),
          );
        }

        if (controller.errorMessage.value.isNotEmpty &&
            controller.movieDetail.value == null) {
          return ErrorView(
            message: controller.errorMessage.value,
            icon: Icons.error_outline,
            onRetry: widget.movieId != null
                ? () => controller.fetchMovieDetails(widget.movieId!)
                : null,
          );
        }

        final movie = controller.movieDetail.value;
        if (movie == null) {
          return const Center(child: Text('Film detayı bulunamadı.'));
        }

        final displayTitle = (movie.title?.trim().isNotEmpty == true)
            ? movie.title!.trim()
            : ((movie.originalTitle?.trim().isNotEmpty == true)
                  ? movie.originalTitle!.trim()
                  : 'Adsız Yapım');

        // "Açık Sayfalar" kartını güncelle (build sırasında RxList'e dokunma-
        // mak için postFrame ile).
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _registerInHistory(movie, displayTitle);
        });

        // Önce TR videoları, ardından diğer dillerdekiler; all-lang isteği
        // arka planda tamamlandıkça Obx listeyi otomatik günceller.
        final videos = controller.combinedVideos;

        return Stack(
          children: [
            SingleChildScrollView(
              controller: _scrollController,
              padding: const EdgeInsets.only(bottom: 32),
              child: MovieDetailBody(
                movie: movie,
                videos: videos,
                displayTitle: displayTitle,
                heroTitleKey: _heroTitleKey,
                selectedCreditTab: _selectedCreditTab,
                selectedMediaTab: _selectedMediaTab,
                selectedReleaseCountryIndex: _selectedReleaseCountryIndex,
                onCreditTabChanged: (idx) =>
                    setState(() => _selectedCreditTab = idx),
                onMediaTabChanged: (idx) =>
                    setState(() => _selectedMediaTab = idx),
                onReleaseCountryChanged: (idx) =>
                    setState(() => _selectedReleaseCountryIndex = idx),
                onWatchTrailer: widget.onWatchTrailer,
                onExploreCollection: _handleExploreCollection,
                onOpenExternalUrl: widget.onOpenExternalUrl,
                onPlayVideo: (video) =>
                    _handleVideoPlay(controller, video, displayTitle),
                onPersonTap: _handlePersonTap,
                onAnalyze: () => _handleAnalyze(movie),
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
