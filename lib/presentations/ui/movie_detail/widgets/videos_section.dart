// lib/presentations/ui/movie_detail/widgets/videos_section.dart
// Video kartı: YouTube küçük resmi + ad/tip/tarih; Medya bölümünün
// "Videolar" sekmesinde kullanılır.
//
// Tıklama davranışı:
// - onPlayVideo verilmişse video, uygulama içi oynatıcı sayfasına gönderilir.
// - Verilmemişse (eski davranış) video harici tarayıcıda açılır.
import 'package:flutter/material.dart';

import '../../../../app/theme/theme_extensions.dart';
import '../../../../data/models/movie_detail_model.dart';
import '../movie_detail_helpers.dart';

/// Video sitesine göre izleme bağlantısı üretir (şimdilik YouTube + Vimeo).
String? videoWatchUrl(MovieDetailResult video) {
  final key = video.key?.trim() ?? '';
  if (key.isEmpty) return null;
  final site = video.site?.toLowerCase() ?? '';
  if (site == 'youtube') {
    return 'https://www.youtube.com/watch?v=$key';
  }
  if (site == 'vimeo') {
    return 'https://vimeo.com/$key';
  }
  return null;
}

/// YouTube küçük resmi; diğer sitelerde yer tutucu gösterilir.
String? videoThumbUrl(MovieDetailResult video) {
  final key = video.key?.trim() ?? '';
  final site = video.site?.toLowerCase() ?? '';
  if (site == 'youtube' && key.isNotEmpty) {
    return 'https://img.youtube.com/vi/$key/mqdefault.jpg';
  }
  return null;
}

/// TMDB video tipini Türkçe etikete çevirir.
String videoTypeLabel(MovieDetailResult video) {
  switch (video.type) {
    case 'Trailer':
      return 'Fragman';
    case 'Teaser':
      return 'Teaser';
    case 'Clip':
      return 'Klip';
    case 'Behind the Scenes':
      return 'Kamera Arkası';
    case 'Bloopers':
      return 'Patlak Sahne';
    case 'Featurette':
      return 'Featurette';
    case 'Recap':
      return 'Özet';
    default:
      return video.type ?? 'Video';
  }
}

/// Tek bir video kartı: küçük resim + oynat ikonu + ad/tip/tarih.
class VideoCard extends StatelessWidget {
  const VideoCard({
    super.key,
    required this.video,
    this.onOpenExternalUrl,
    this.onPlayVideo,
  });

  final MovieDetailResult video;
  final void Function(String url, String label)? onOpenExternalUrl;

  /// Verilirse video, harici tarayıcı yerine uygulama içi
  /// oynatıcı sayfasına (`AppRoutes.videoPlayer`) gönderilir.
  final void Function(MovieDetailResult video)? onPlayVideo;

  void _handleTap() {
    if (onPlayVideo != null) {
      onPlayVideo!(video);
      return;
    }

    final url = videoWatchUrl(video);
    if (url != null && onOpenExternalUrl != null) {
      onOpenExternalUrl!(url, video.name ?? 'Video');
    }
  }

  @override
  Widget build(BuildContext context) {
    final thumb = videoThumbUrl(video);
    final url = videoWatchUrl(video);
    final isOfficial = video.official == true;
    final canTap =
        onPlayVideo != null || (url != null && onOpenExternalUrl != null);

    return GestureDetector(
      onTap: canTap ? _handleTap : null,
      child: Container(
        width: 264,
        decoration: BoxDecoration(
          color: context.scheme.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: context.scheme.outlineVariant.withValues(alpha: 0.40),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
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
                            size: 26,
                            color: context.scheme.onSurfaceVariant,
                          ),
                        ),
                  // Karartma + oynat ikonu
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black26,
                          Colors.transparent,
                          Colors.black38,
                        ],
                        stops: [0, 0.5, 1],
                      ),
                    ),
                  ),
                  Center(
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.55),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.play_arrow_rounded,
                        color: Colors.white,
                        size: 30,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    video.name ?? 'İsimsiz video',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: context.scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Text(
                        videoTypeLabel(video),
                        style: TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 11,
                          color: context.scheme.onSurfaceVariant,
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
                      if (isOfficial) ...[
                        const SizedBox(width: 6),
                        Icon(
                          Icons.verified_outlined,
                          size: 13,
                          color: context.scheme.primary,
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
