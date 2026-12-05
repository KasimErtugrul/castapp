// lib/presentations/ui/tv_season_detail/widgets/tv_season_hero_section.dart
// Sezon detayı üst bölümü: poster + başlık + sezon/bölüm/tarih meta bilgisi
// + puan + fragman butonu. Dizi hero bölümünün sezona uyarlanmış hâli.
import 'package:flutter/material.dart';

import '../../../../../data/models/tv_season_detail_model.dart';
import '../../movie_detail/movie_detail_helpers.dart';

class TvSeasonHeroSection extends StatelessWidget {
  const TvSeasonHeroSection({
    super.key,
    required this.season,
    required this.displayTitle,
    required this.heroTitleKey,
    this.onWatchTrailer,
  });

  final TvSeasonDetailModel season;
  final String displayTitle;
  final Key? heroTitleKey;

  /// Verilirse "Fragman" butonu gösterilir (sayfa tarafı sezonda fragman
  /// olup olmadığını kontrol ederek callback verir).
  final VoidCallback? onWatchTrailer;

  @override
  Widget build(BuildContext context) {
    final poster = movieImageUrl(season.posterPath, size: 'w780');
    final episodes = season.episodes ?? const <TvSeasonEpisode>[];
    final episodeCount = episodes.isNotEmpty ? episodes.length : null;
    final seasonNo = season.seasonNumber;
    final isSpecial = seasonNo != null && seasonNo == 0;
    final vote = season.voteAverage;
    final hasVote = vote != null && vote > 0;

    final meta = <String>[
      if (isSpecial) 'Özel Bölümler',
      if (!isSpecial && seasonNo != null) '$seasonNo. Sezon',
      if (episodeCount != null && episodeCount > 0) '$episodeCount bölüm',
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 224,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (poster != null)
                Image.network(
                  poster,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Container(color: movieImageScrim),
                )
              else
                Container(color: movieImageScrim),
              // Okunabilirlik için koyu gradyan.
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Color(0xCC2D3133),
                      Color(0xF02D3133),
                    ],
                    stops: [0.35, 0.72, 1.0],
                  ),
                ),
              ),
              Positioned(
                left: 16,
                right: 16,
                bottom: 16,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (meta.isNotEmpty)
                      Text(
                        meta.join(' • '),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: movieOnImage.withValues(alpha: 0.85),
                        ),
                      ),
                    const SizedBox(height: 6),
                    Text(
                      displayTitle,
                      key: heroTitleKey,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: movieOnImage,
                        height: 1.15,
                      ),
                    ),
                    if (hasVote) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            size: 18,
                            color: Colors.amber,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            movieFormatDecimal(vote, decimals: 1),
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: movieOnImage,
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
        if (onWatchTrailer != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: FilledButton.icon(
              onPressed: onWatchTrailer,
              icon: const Icon(Icons.play_circle_outline, size: 20),
              label: const Text('Fragman Oynat'),
            ),
          ),
      ],
    );
  }
}
