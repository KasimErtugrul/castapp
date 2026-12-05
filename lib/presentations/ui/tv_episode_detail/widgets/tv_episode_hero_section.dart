// lib/presentations/ui/tv_episode_detail/widgets/tv_episode_hero_section.dart
// Bölüm detayı üst bölümü: kare görseli (still) + sezon/bölüm meta bilgisi
// + tarih/süre/puan + başlık. Sezon hero bölümünün bölüme uyarlanmış hâli.
import 'package:flutter/material.dart';

import '../../../../data/models/tv_episode_detail_model.dart';
import '../../movie_detail/movie_detail_helpers.dart';

class TvEpisodeHeroSection extends StatelessWidget {
  const TvEpisodeHeroSection({
    super.key,
    required this.episode,
    required this.displayTitle,
    required this.heroTitleKey,
    this.onWatchTrailer,
  });

  final TvEpisodeDetailModel episode;
  final String displayTitle;
  final Key? heroTitleKey;

  /// Verilirse "Fragman" butonu gösterilir (sayfa tarafı bölümde fragman
  /// olup olmadığını kontrol ederek callback verir).
  final VoidCallback? onWatchTrailer;

  @override
  Widget build(BuildContext context) {
    final still = movieImageUrl(episode.stillPath, size: 'w780');
    final seasonNo = episode.seasonNumber;
    final episodeNo = episode.episodeNumber;
    final vote = episode.voteAverage;
    final hasVote = vote != null && vote > 0;

    final meta = <String>[
      if (seasonNo != null && episodeNo != null) 'S$seasonNo · B$episodeNo',
      if (episode.airDate != null) movieFormatDate(episode.airDate),
      if ((episode.runtime ?? 0) > 0) movieFormatRuntime(episode.runtime),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AspectRatio(
          aspectRatio: 16 / 9,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (still != null)
                Image.network(
                  still,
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
