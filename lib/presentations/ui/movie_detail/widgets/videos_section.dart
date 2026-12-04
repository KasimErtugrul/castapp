// lib/presentations/ui/movie_detail/widgets/videos_section.dart
// "Videolar" bölümü: fragman / teaser küçük resimleri, tıklayınca harici açılır.
import 'package:flutter/material.dart';

import '../../../../app/theme/theme_extensions.dart';
import '../../../../data/models/movie_detail_model.dart';
import '../movie_detail_helpers.dart';

class MovieVideosSection extends StatelessWidget {
  const MovieVideosSection({
    super.key,
    required this.videos,
    this.onOpenExternalUrl,
  });

  final List<MovieDetailResult> videos;
  final void Function(String url, String label)? onOpenExternalUrl;

  /// Video sitesine göre izleme bağlantısı üretir (şimdilik YouTube + Vimeo).
  String? _watchUrl(MovieDetailResult video) {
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
  String? _thumbUrl(MovieDetailResult video) {
    final key = video.key?.trim() ?? '';
    final site = video.site?.toLowerCase() ?? '';
    if (site == 'youtube' && key.isNotEmpty) {
      return 'https://img.youtube.com/vi/$key/mqdefault.jpg';
    }
    return null;
  }

  String _typeLabel(MovieDetailResult video) {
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

  @override
  Widget build(BuildContext context) {
    if (videos.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Videolar',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: context.scheme.onSurface,
              ),
            ),
            Text(
              '${videos.length} video',
              style: TextStyle(
                fontSize: 12,
                color: context.scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 170,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: videos.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final video = videos[index];
              final thumb = _thumbUrl(video);
              final url = _watchUrl(video);
              final isOfficial = video.official == true;

              return GestureDetector(
                onTap: (url != null && onOpenExternalUrl != null)
                    ? () => onOpenExternalUrl!(url, video.name ?? 'Video')
                    : null,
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
                                  _typeLabel(video),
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
            },
          ),
        ),
      ],
    );
  }
}
