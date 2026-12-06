// lib/presentations/ui/video_player/video_player_page.dart
// Video oynatıcı sayfası: üstte YouTube player, altında aynı filmin
// diğer videolarının listesi. Listeden bir videoya basınca player
// o videoya geçer (yeni controller oluşturmadan, loadVideoById ile).
// App bar'daki katman butonu "Açık Sayfalar" (recents) panelini açar.
//
// Beklenen Get.arguments:
// {
//   'videos': List<MovieDetailResult>,   // film detayındaki birleşik video listesi
//   'initialIndex': int,                 // oynatılmaya başlanacak videonun indeksi
//   'movieTitle': String,                // app bar başlığı (film adı)
// }
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

import '../../../app/settings/settings_service.dart';
import '../../../app/theme/theme_extensions.dart';
import '../../../app/utils/page_history_service.dart';
import '../../../data/models/movie_detail_model.dart';
import '../movie_detail/movie_detail_helpers.dart';
import '../movie_detail/widgets/videos_section.dart';
import '../page_stack/page_stack_sheet.dart';

class VideoPlayerPage extends StatefulWidget {
  const VideoPlayerPage({super.key});

  @override
  State<VideoPlayerPage> createState() => _VideoPlayerPageState();
}

class _VideoPlayerPageState extends State<VideoPlayerPage> {
  YoutubePlayerController? _controller;

  List<MovieDetailResult> _videos = const <MovieDetailResult>[];
  String _movieTitle = 'Video Oynatıcı';
  int _selectedIndex = -1;

  @override
  void initState() {
    super.initState();
    _readArguments();

    final initialKey = _youtubeKey(_videos, _selectedIndex);
    if (initialKey != null) {
      _controller = _createController(initialKey);
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _registerInHistory();
    });
  }

  @override
  void dispose() {
    _controller?.close();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // Argümanlar ve yardımcılar
  // ---------------------------------------------------------------------------

  void _readArguments() {
    final args = Get.arguments;
    if (args is! Map) return;

    final rawVideos = args['videos'];
    if (rawVideos is List) {
      _videos = rawVideos.whereType<MovieDetailResult>().toList();
    }

    final index = args['initialIndex'];
    if (index is int && index >= 0 && index < _videos.length) {
      _selectedIndex = index;
    }

    final title = args['movieTitle'];
    if (title is String && title.trim().isNotEmpty) {
      _movieTitle = title.trim();
    }
  }

  /// Verilen indeksteki video YouTube'a aitse video anahtarını döner.
  /// YouTube dışı (örn. Vimeo) ya da anahtarsız videolarda null döner.
  String? _youtubeKey(List<MovieDetailResult> videos, int index) {
    if (index < 0 || index >= videos.length) return null;
    final video = videos[index];
    final isYouTube = (video.site?.toLowerCase() ?? '') == 'youtube';
    if (!isYouTube) return null;
    final key = video.key?.trim() ?? '';
    return key.isEmpty ? null : key;
  }

  YoutubePlayerController _createController(String videoId) {
    // Oynatıcı davranışı ayarlardan okunur: otomatik oynatma, altyazı ve
    // sessiz başlatma tercihi. Ayar servisi yoksa varsayılanlar kullanılır.
    final settings = SettingsService.tryGet();
    return YoutubePlayerController.fromVideoId(
      videoId: videoId,
      autoPlay: settings?.videoAutoplay.value ?? true,
      params: YoutubePlayerParams(
        showControls: true,
        showFullscreenButton: true,
        enableCaption: settings?.videoCaptions.value ?? false,
        playsInline: true,
        mute: settings?.videoStartMuted.value ?? false,
      ),
    );
  }

  MovieDetailResult? get _currentVideo =>
      (_selectedIndex >= 0 && _selectedIndex < _videos.length)
          ? _videos[_selectedIndex]
          : null;

  /// Bu sayfayı "Açık Sayfalar" paneline kaydeder: kart başlığı = film adı,
  /// kart görseli = oynatılan videonun küçük resmi.
  void _registerInHistory() {
    if (!mounted || !Get.isRegistered<PageHistoryService>()) return;

    final current = _currentVideo;
    Get.find<PageHistoryService>().upsertMeta(
      context,
      title: _movieTitle,
      subtitle: 'Video: ${current?.name ?? 'Oynatıcı'}',
      imageUrl: (current != null) ? videoThumbUrl(current) : null,
    );
  }

  // ---------------------------------------------------------------------------
  // Etkileşimler
  // ---------------------------------------------------------------------------

  void _selectVideo(int index) {
    final key = _youtubeKey(_videos, index);
    if (key == null) {
      Get.snackbar(
        'Oynatılamıyor',
        'Bu video YouTube kaynağıyla uygulama içinde açılamıyor.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    setState(() => _selectedIndex = index);

    final controller = _controller;
    if (controller == null) {
      // İlk seçilen video YouTube dışıysa controller hiç oluşmamış olabilir;
      // artık bir YouTube videosu seçildiği için player'ı oluştur.
      _controller = _createController(key);
    } else {
      controller.loadVideoById(videoId: key);
    }

    // Kart metadata'sını yeni videoya göre güncelle.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _registerInHistory();
    });
  }

  // ---------------------------------------------------------------------------
  // Arayüz
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.scheme.surface,
      appBar: AppBar(
        backgroundColor: context.scheme.surface,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: context.scheme.onSurface),
          tooltip: 'Geri dön',
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Text(
          _movieTitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: context.scheme.onSurface,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.layers_outlined, color: context.scheme.onSurface),
            tooltip: 'Açık sayfalar',
            onPressed: () => showOpenPagesSheet(context),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildPlayer(context),
          _buildCurrentVideoInfo(context),
          Divider(
            height: 1,
            thickness: 1,
            color: context.scheme.outlineVariant.withValues(alpha: 0.40),
          ),
          Expanded(child: _buildOtherVideos(context)),
        ],
      ),
    );
  }

  Widget _buildPlayer(BuildContext context) {
    final controller = _controller;
    final Widget child;

    if (controller == null) {
      child = Container(
        color: Colors.black,
        alignment: Alignment.center,
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.videocam_off_outlined,
              size: 32,
              color: Colors.white54,
            ),
            const SizedBox(height: 8),
            const Text(
              'Bu video YouTube üzerinden oynatılamıyor.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white70, fontSize: 13),
            ),
          ],
        ),
      );
    } else {
      child = YoutubePlayer(
        controller: controller,
        aspectRatio: 16 / 9,
      );
    }

    return ColoredBox(
      color: Colors.black,
      child: SizedBox(
        width: double.infinity,
        child: AspectRatio(aspectRatio: 16 / 9, child: child),
      ),
    );
  }

  Widget _buildCurrentVideoInfo(BuildContext context) {
    final video = _currentVideo;
    if (video == null) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            video.name ?? 'İsimsiz video',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: context.scheme.onSurface,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Text(
                videoTypeLabel(video),
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 12,
                  color: context.scheme.onSurfaceVariant,
                ),
              ),
              if (video.publishedAt != null) ...[
                Text(
                  ' • ',
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 12,
                    color: context.scheme.onSurfaceVariant,
                  ),
                ),
                Text(
                  movieFormatDate(video.publishedAt!),
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 12,
                    color: context.scheme.onSurfaceVariant,
                  ),
                ),
              ],
              if (video.official == true) ...[
                const SizedBox(width: 6),
                Icon(
                  Icons.verified_outlined,
                  size: 14,
                  color: context.scheme.primary,
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOtherVideos(BuildContext context) {
    if (_videos.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.videocam_outlined,
              size: 26,
              color: context.scheme.onSurfaceVariant,
            ),
            const SizedBox(height: 8),
            Text(
              'Bu film için gösterilecek video bulunamadı.',
              style: TextStyle(
                fontSize: 13,
                color: context.scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Text(
            'Diğer Videolar (${_videos.length})',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: context.scheme.onSurface,
            ),
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            itemCount: _videos.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              return _OtherVideoTile(
                video: _videos[index],
                isPlaying: index == _selectedIndex,
                onTap: () => _selectVideo(index),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// Alttaki listede yer alan tek bir video satırı: küçük resim + ad/tip/tarih.
class _OtherVideoTile extends StatelessWidget {
  const _OtherVideoTile({
    required this.video,
    required this.isPlaying,
    required this.onTap,
  });

  final MovieDetailResult video;
  final bool isPlaying;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final thumb = videoThumbUrl(video);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: context.scheme.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isPlaying
                ? context.scheme.primary.withValues(alpha: 0.80)
                : context.scheme.outlineVariant.withValues(alpha: 0.40),
            width: isPlaying ? 1.6 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            children: [
              // Küçük resim
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: SizedBox(
                  width: 120,
                  height: 68,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      (thumb != null)
                          ? Image.network(
                              thumb,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => Container(
                                color: context.scheme.surfaceContainerLow,
                              ),
                            )
                          : Container(
                              color: context.scheme.surfaceContainerLow,
                              child: Icon(
                                Icons.videocam_outlined,
                                size: 22,
                                color: context.scheme.onSurfaceVariant,
                              ),
                            ),
                      Center(
                        child: Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.55),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            isPlaying
                                ? Icons.pause_rounded
                                : Icons.play_arrow_rounded,
                            color: Colors.white,
                            size: 22,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // Ad + tip + tarih
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      video.name ?? 'İsimsiz video',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: isPlaying
                            ? context.scheme.primary
                            : context.scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            videoTypeLabel(video),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 11,
                              color: context.scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                        if (video.publishedAt != null) ...[
                          Text(
                            ' • ',
                            style: TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 11,
                              color: context.scheme.onSurfaceVariant,
                            ),
                          ),
                          Text(
                            movieFormatDate(video.publishedAt!),
                            style: TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 11,
                              color: context.scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (isPlaying)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          'Oynatılıyor',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: context.scheme.primary,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
