// lib/presentations/ui/common_titles/widgets/common_title_card.dart
// Ortak yapım kartı: poster + tür rozeti + başlık + puan + kişiler.
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../app/theme/theme_extensions.dart';
import '../../../../data/models/common_title_model.dart';
import '../../common/tmdb_image.dart';

class CommonTitleCard extends StatelessWidget {
  const CommonTitleCard({super.key, required this.item});

  final CommonTitleModel item;

  String get _displayTitle {
    if (item.title.trim().isNotEmpty) return item.title.trim();
    if (item.originalTitle != null && item.originalTitle!.trim().isNotEmpty) {
      return item.originalTitle!.trim();
    }
    return 'Başlıksız Yapım';
  }

  void _openMovieDetail() {
    if (!item.isMovie) return;
    Get.toNamed(
      '${AppRoutes.movieDetail}?movieId=${item.titleId}',
      arguments: {
        'movieId': item.titleId,
        'mediaType': item.mediaType,
        'title': _displayTitle,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final poster = item.posterPath ?? item.backdropPath;
    final year = item.releaseDate?.year.toString();
    final isMovie = item.isMovie;

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      color: isMovie ? context.appColors.movieSurface : context.appColors.seriesSurface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: isMovie ? context.appColors.movieBorder : context.appColors.seriesBorder,
        ),
      ),
      child: InkWell(
        onTap: isMovie ? _openMovieDetail : null,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(
                  width: 66,
                  height: 98,
                  child: PosterThumb(path: poster),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: isMovie
                                ? context.appColors.movieBadgeBg
                                : context.appColors.seriesBadgeBg,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            isMovie ? 'FİLM' : 'DİZİ',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: isMovie
                                  ? context.appColors.movieBadgeFg
                                  : context.appColors.seriesBadgeFg,
                            ),
                          ),
                        ),
                        if (year != null) ...[
                          const SizedBox(width: 8),
                          Text(
                            year,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: context.scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                        const Spacer(),
                        if ((item.voteAverage ?? 0) > 0) ...[
                          Icon(
                            Icons.star_rounded,
                            size: 16,
                            color: context.appColors.star,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            item.voteAverage!.toStringAsFixed(1),
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _displayTitle,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (item.originalTitle != null &&
                        item.originalTitle!.trim().isNotEmpty &&
                        item.originalTitle!.trim() != _displayTitle)
                      Text(
                        item.originalTitle!.trim(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: context.scheme.onSurfaceVariant,
                        ),
                      ),
                    if (item.overview != null &&
                        item.overview!.trim().isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        item.overview!.trim(),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.35,
                          color: context.scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                    if (item.people.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          for (final person in item.people)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: context.scheme.onSurface.withValues(alpha: 0.05),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                person.name,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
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

/// Küçük poster görseli; yolu yoksa film ikonu gösterir.
class PosterThumb extends StatelessWidget {
  const PosterThumb({super.key, required this.path});

  final String? path;

  @override
  Widget build(BuildContext context) {
    final placeholder = Container(
      color: context.scheme.surfaceContainerHigh,
      alignment: Alignment.center,
      child: Icon(Icons.movie_outlined, color: context.scheme.outline),
    );

    final raw = path?.trim();
    if (raw == null || raw.isEmpty) return placeholder;

    final formatted = raw.startsWith('/') ? raw : '/$raw';
    return Image.network(
      '$tmdbImageBase/w185$formatted',
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => placeholder,
    );
  }
}
