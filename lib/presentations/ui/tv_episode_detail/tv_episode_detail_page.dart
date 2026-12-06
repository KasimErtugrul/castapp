// lib/presentations/ui/tv_episode_detail/tv_episode_detail_page.dart
// Bölüm detayı sayfası: sezon detayı sayfasıyla aynı şablon.
// - Kaydırma dinleyicisi + dinamik app bar (title opacity, katman butonu)
// - Tag'li controller deseni: her (dizi, sezon, bölüm) üçlüsü kendi
//   controller örneğini kullanır; A bölümünden B bölümüne geçişte B
//   yüklenene kadar ekranda CircularProgressIndicator görünür, önceki
//   bölümün verisi gösterilmez.
// - Video kartlarına basınca uygulama içi oynatıcı sayfası açılır.
// - "Açık Sayfalar" (recents) paneline 'Bölüm Detayı' olarak kaydedilir.
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../app/theme/theme_extensions.dart';
import '../../../app/utils/page_history_service.dart';
import '../../../app/settings/settings_service.dart';
import '../../../data/models/movie_detail_model.dart';
import '../../../data/models/tv_episode_detail_model.dart';
import '../../controllers/tv_episode_detail_controller.dart';
import '../common/error_view.dart';
import '../movie_detail/movie_detail_helpers.dart';
import '../page_stack/page_stack_sheet.dart';
import 'widgets/tv_episode_detail_body.dart';

class TvEpisodeDetailPage extends StatefulWidget {
  const TvEpisodeDetailPage({
    super.key,
    this.seriesId,
    this.seasonNumber,
    this.episodeNumber,
    this.onShare,
    this.onBookmark,
    this.onWatchTrailer,
    this.onOpenExternalUrl,
    this.onPersonTap,
    this.onPlayVideo,
  });

  final int? seriesId;
  final int? seasonNumber;
  final int? episodeNumber;
  final VoidCallback? onShare;
  final VoidCallback? onBookmark;

  /// Verilirse "Fragman" butonuna basınca bu callback çağrılır. Verilmezse
  /// varsayılan olarak bölümdeki ilk fragman oynatıcı sayfasında açılır.
  final void Function(MovieDetailResult trailer)? onWatchTrailer;
  final void Function(String url, String label)? onOpenExternalUrl;

  /// Verilirse video kartına basınca harici tarayıcı yerine bu callback
  /// çağrılır. Verilmezse varsayılan olarak oynatıcı sayfasına gidilir.
  final void Function(MovieDetailResult video)? onPlayVideo;
  final void Function(int personId, String? personName)? onPersonTap;

  /// Recents kartı ve app bar için dizi adı (isteğe bağlı); bölüm kartına
  /// basıldığında arguments ile taşınır.
  static const String argSeriesTitle = 'seriesTitle';

  @override
  State<TvEpisodeDetailPage> createState() => _TvEpisodeDetailPageState();
}

class _TvEpisodeDetailPageState extends State<TvEpisodeDetailPage> {
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _heroTitleKey = GlobalKey();

  bool _showAppBarTitle = false;
  int _selectedCreditTab = 0; // 0: Oyuncular, 1: Ekip
  int _selectedMediaTab = 0; // 0: Kareler, 3: Videolar

  TvEpisodeDetailController? _controller;
  String? _seriesTitle;

  /// Bu sayfanın (dizi, sezon, bölüm) üçlüsüne ait controller'ı bulur.
  /// Controller'lar üçlü başına ayrı örnek olarak
  /// (tag: tvEpisodeDetail_<id>_s<num>_e<num>) kaydedilir.
  TvEpisodeDetailController? _resolveController() {
    final found = _controller;
    if (found != null) return found;

    final id = widget.seriesId;
    final sNum = widget.seasonNumber;
    final eNum = widget.episodeNumber;
    if (id != null && id > 0 && sNum != null && eNum != null) {
      final tag = TvEpisodeDetailController.tagFor(id, sNum, eNum);
      if (Get.isRegistered<TvEpisodeDetailController>(tag: tag)) {
        return Get.find<TvEpisodeDetailController>(tag: tag);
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
      final t = args[TvEpisodeDetailPage.argSeriesTitle];
      if (t is String && t.trim().isNotEmpty) _seriesTitle = t.trim();
    }

    final id = widget.seriesId;
    final sNum = widget.seasonNumber;
    final eNum = widget.episodeNumber;
    if (id != null && id > 0 && sNum != null && eNum != null) {
      final tag = TvEpisodeDetailController.tagFor(id, sNum, eNum);
      if (Get.isRegistered<TvEpisodeDetailController>(tag: tag)) {
        final controller = Get.find<TvEpisodeDetailController>(tag: tag);
        _controller = controller;

        // Bu bölüme ait veri henüz yoksa isteği initState içinde başlat.
        // isLoading ilk build'den önce true olur; böylece ekranda en
        // baştan itibaren CircularProgressIndicator görünür ve başka bir
        // bölümün (önceki sayfanın) verisi asla gösterilmez.
        if (controller.episodeDetail.value == null &&
            !controller.isLoading.value) {
          controller.fetchTvEpisodeDetails(id, sNum, eNum);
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
    final videos = controller?.episodeDetail.value?.videos?.results ??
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

  /// "Fragman" butonu: bölümdeki ilk Trailer tipi videoyu oynatıcıda açar.
  void _handleWatchTrailer(String displayTitle) {
    final controller = _resolveController();
    final videos = controller?.episodeDetail.value?.videos?.results ??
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
  /// "Dizi Adı · B<num>. Bölüm", kart görseli = bölüm karesi.
  void _registerInHistory(TvEpisodeDetailModel episode, String cardTitle) {
    if (!Get.isRegistered<PageHistoryService>()) return;

    Get.find<PageHistoryService>().upsertMeta(
      context,
      title: cardTitle,
      subtitle: 'Bölüm Detayı',
      imageUrl: movieImageUrl(episode.stillPath, size: 'w300'),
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
          title: const Text('Bölüm Detayı'),
        ),
        body: const Center(child: Text('TvEpisodeDetailController bulunamadı.')),
      );
    }

    return Scaffold(
      backgroundColor: context.scheme.surface,
      body: Obx(() {
        if (controller.isLoading.value &&
            controller.episodeDetail.value == null) {
          return Center(
            child: CircularProgressIndicator(color: context.scheme.primary),
          );
        }

        if (controller.errorMessage.value.isNotEmpty &&
            controller.episodeDetail.value == null) {
          return ErrorView(
            message: controller.errorMessage.value,
            icon: Icons.error_outline,
            onRetry: (widget.seriesId != null &&
                    widget.seasonNumber != null &&
                    widget.episodeNumber != null)
                ? () => controller.fetchTvEpisodeDetails(
                    widget.seriesId!,
                    widget.seasonNumber!,
                    widget.episodeNumber!,
                  )
                : null,
          );
        }

        final episode = controller.episodeDetail.value;
        if (episode == null) {
          return const Center(child: Text('Bölüm detayı bulunamadı.'));
        }

        final episodeNo =
            episode.episodeNumber ?? widget.episodeNumber ?? 0;
        final displayTitle = (episode.name?.trim().isNotEmpty == true)
            ? episode.name!.trim()
            : '$episodeNo. Bölüm';

        final appBarTitle = (_seriesTitle != null)
            ? '$_seriesTitle · $displayTitle'
            : displayTitle;
        final cardTitle = appBarTitle;

        // "Açık Sayfalar" kartını güncelle (build sırasında Rx'e dokunma-
        // mak için postFrame ile).
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _registerInHistory(episode, cardTitle);
        });

        final videos = episode.videos?.results ?? const <MovieDetailResult>[];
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
              child: TvEpisodeDetailBody(
                episode: episode,
                videos: videos,
                displayTitle: displayTitle,
                heroTitleKey: _heroTitleKey,
                selectedCreditTab: _selectedCreditTab,
                selectedMediaTab: _selectedMediaTab,
                onCreditTabChanged: (idx) =>
                    setState(() => _selectedCreditTab = idx),
                onMediaTabChanged: (idx) =>
                    setState(() => _selectedMediaTab = idx),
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
