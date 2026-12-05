// lib/presentations/ui/tv_series_detail/widgets/tv_seasons_section.dart
// "Sezonlar" bölümü: yatay sezon kartları (poster + ad + bölüm sayısı + tarih).
// Kartına basılınca sezon detayı sayfası açılır (onSeasonTap).
import 'package:flutter/material.dart';

import '../../../../app/theme/theme_extensions.dart';
import '../../../../data/models/tv_series_detail_model.dart';
import '../../movie_detail/movie_detail_helpers.dart';

class TvSeasonsSection extends StatelessWidget {
  const TvSeasonsSection({super.key, required this.seasons, this.onSeasonTap});

  final List<TvSeason> seasons;

  /// Verilirse sezon kartına basınca çağrılır (sezon detay sayfasına geçiş).
  final void Function(TvSeason season)? onSeasonTap;

  @override
  Widget build(BuildContext context) {
    if (seasons.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Sezonlar',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: context.scheme.onSurface,
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 268,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: seasons.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final season = seasons[index];
              final poster = movieImageUrl(season.posterPath, size: 'w185');
              final seasonNo = season.seasonNumber;
              final isSpecial = seasonNo != null && seasonNo == 0;
              final title =
                  (season.name?.trim().isNotEmpty == true)
                  ? season.name!.trim()
                  : (isSpecial ? 'Özel Bölümler' : '$seasonNo. Sezon');
              final episodeCount = season.episodeCount ?? 0;
              final airDate = season.airDate;
              final year = airDate != null ? '${airDate.year}' : '—';
              final vote = season.voteAverage;
              final hasVote = vote != null && vote > 0;

              return Container(
                width: 136,
                decoration: BoxDecoration(
                  color: context.scheme.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: context.scheme.outlineVariant.withValues(alpha: 0.40),
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: onSeasonTap == null
                      ? null
                      : () => onSeasonTap!(season),
                  child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          poster != null
                              ? Image.network(
                                  poster,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) =>
                                      _posterFallback(context),
                                )
                              : _posterFallback(context),
                          if (isSpecial)
                            Positioned(
                              top: 6,
                              left: 6,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.65),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: const Text(
                                  'ÖZEL',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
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
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: context.scheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '$episodeCount bölüm • $year',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              color: context.scheme.onSurfaceVariant,
                            ),
                          ),
                          if (hasVote) ...[
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(
                                  Icons.star,
                                  size: 12,
                                  color: context.scheme.secondary,
                                ),
                                const SizedBox(width: 3),
                                Text(
                                  movieFormatDecimal(vote, decimals: 1),
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: context.scheme.onSurfaceVariant,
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
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _posterFallback(BuildContext context) {
    return Container(
      color: context.scheme.surfaceContainerLow,
      alignment: Alignment.center,
      child: Icon(
        Icons.video_library_outlined,
        size: 26,
        color: context.scheme.onSurfaceVariant,
      ),
    );
  }
}
