// lib/presentations/ui/movie_detail/widgets/media_section.dart
// "Medya" bölümü: Kareler / Afiş / Logo / Videolar sekmeleri + yatay liste.
// Kare/Afiş/Logo kartlarına basınca tam ekran ImageGalleryPage açılır
// (Hero animasyonlu).
import 'package:flutter/material.dart';

import '../../../../app/theme/theme_extensions.dart';
import '../../../../data/models/movie_detail_model.dart';
import '../movie_detail_helpers.dart';
import 'image_gallery_page.dart';
import 'pill_segment.dart';
import 'videos_section.dart';

class MovieMediaSection extends StatelessWidget {
  const MovieMediaSection({
    super.key,
    required this.backdrops,
    required this.posters,
    required this.logos,
    required this.videos,
    required this.selectedTab,
    required this.onTabChanged,
    this.onOpenExternalUrl,
    this.onPlayVideo,
  });

  final List<Backdrop> backdrops;
  final List<Backdrop> posters;
  final List<Backdrop> logos;
  final List<MovieDetailResult> videos;
  final int selectedTab; // 0: Kareler, 1: Afiş, 2: Logo, 3: Videolar
  final ValueChanged<int> onTabChanged;
  final void Function(String url, String label)? onOpenExternalUrl;

  /// Verilirse video kartına basınca harici tarayıcı yerine
  /// uygulama içi oynatıcı sayfası açılır.
  final void Function(MovieDetailResult video)? onPlayVideo;

  /// Seçili görsel sekmesinin galeri başlığı.
  String get _galleryTitle {
    switch (selectedTab) {
      case 0:
        return 'Kareler';
      case 1:
        return 'Afiş';
      case 2:
        return 'Logo';
      default:
        return 'Galeri';
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeItems = selectedTab == 0
        ? backdrops
        : (selectedTab == 1 ? posters : logos);
    final size = selectedTab == 0
        ? 'w780'
        : (selectedTab == 1 ? 'w342' : 'w300');
    final isPoster = selectedTab == 1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Medya',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: context.scheme.onSurface,
              ),
            ),
            PillSegmentGroup(
              children: [
                PillSegment(
                  label: 'Kareler (${backdrops.length})',
                  selected: selectedTab == 0,
                  onTap: () => onTabChanged(0),
                ),
                PillSegment(
                  label: 'Afiş (${posters.length})',
                  selected: selectedTab == 1,
                  onTap: () => onTabChanged(1),
                ),
                PillSegment(
                  label: 'Logo (${logos.length})',
                  selected: selectedTab == 2,
                  onTap: () => onTabChanged(2),
                ),
                PillSegment(
                  label: 'Videolar (${videos.length})',
                  selected: selectedTab == 3,
                  onTap: () => onTabChanged(3),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (selectedTab == 3)
          (videos.isEmpty)
              ? _buildEmptyBox(
                  context,
                  icon: Icons.videocam_outlined,
                  text: 'Bu film için henüz video eklenmemiş.',
                )
              : SizedBox(
                  height: 186,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: videos.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 12),
                    itemBuilder: (context, index) => VideoCard(
                      video: videos[index],
                      onOpenExternalUrl: onOpenExternalUrl,
                      onPlayVideo: onPlayVideo,
                    ),
                  ),
                )
        else if (activeItems.isEmpty)
          _buildEmptyBox(
            context,
            icon: Icons.image_not_supported,
            text: 'Bu kategori için henüz görsel eklenmemiş.',
          )
        else
          SizedBox(
            height: isPoster ? 236 : 186,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: activeItems.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final img = activeItems[index];
                final url = movieImageUrl(img.filePath, size: size);
                final dims = '${img.width ?? '—'}×${img.height ?? '—'}';
                final lang = (img.iso6391 != null && img.iso6391!.isNotEmpty)
                    ? ' • ${img.iso6391!.toUpperCase()}'
                    : '';
                final score =
                    '★ ${movieFormatDecimal(img.voteAverage, decimals: 1)} (${movieFormatInt(img.voteCount)})';

                return GestureDetector(
                  // Görsel kartına basınca tam ekran galeri açılır.
                  onTap: () => ImageGalleryPage.push(
                    context,
                    items: activeItems,
                    initialIndex: index,
                    title: _galleryTitle,
                  ),
                  child: Container(
                    width: isPoster ? 136 : 256,
                    decoration: BoxDecoration(
                      color: context.scheme.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color:
                            context.scheme.outlineVariant.withValues(alpha: 0.40),
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          // Galerideki Hero ile aynı tag: açılışta
                          // büyüme animasyonu yapar.
                          child: Hero(
                            tag: 'media-${img.filePath}',
                            child: url != null
                                ? Image.network(
                                    url,
                                    fit: isPoster
                                        ? BoxFit.cover
                                        : (selectedTab == 2
                                              ? BoxFit.contain
                                              : BoxFit.cover),
                                    errorBuilder: (_, _, _) => Container(
                                        color:
                                            context.scheme.surfaceContainerLow),
                                  )
                                : Container(
                                    color: context.scheme.surfaceContainerLow),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(8),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Flexible(
                                child: Text(
                                  '$dims$lang',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontFamily: 'monospace',
                                    fontSize: 11,
                                    color: context.scheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                score,
                                style: TextStyle(
                                  fontFamily: 'monospace',
                                  fontSize: 11,
                                  color: context.scheme.onSurfaceVariant,
                                ),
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

  Widget _buildEmptyBox(
    BuildContext context, {
    required IconData icon,
    required String text,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(icon, size: 22, color: context.scheme.onSurfaceVariant),
          const SizedBox(height: 6),
          Text(
            text,
            style: TextStyle(
              fontSize: 12,
              color: context.scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
