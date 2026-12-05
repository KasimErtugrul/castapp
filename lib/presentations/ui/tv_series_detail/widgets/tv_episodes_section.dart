// lib/presentations/ui/tv_series_detail/widgets/tv_episodes_section.dart
// "Bölümler" bölümü: son yayınlanan ve sıradaki bölüm kartları.
import 'package:flutter/material.dart';

import '../../../../app/theme/theme_extensions.dart';
import '../../../../data/models/tv_series_detail_model.dart';
import '../../movie_detail/movie_detail_helpers.dart';

class TvEpisodesSection extends StatelessWidget {
  const TvEpisodesSection({
    super.key,
    required this.lastEpisode,
    this.nextEpisode,
  });

  final TvEpisode? lastEpisode;
  final TvEpisode? nextEpisode;

  @override
  Widget build(BuildContext context) {
    if (lastEpisode == null && nextEpisode == null) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Bölümler',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: context.scheme.onSurface,
          ),
        ),
        const SizedBox(height: 12),
        if (lastEpisode != null)
          _EpisodeCard(
            episode: lastEpisode!,
            headerLabel: 'Son Bölüm',
            headerIcon: Icons.history_outlined,
          ),
        if (nextEpisode != null) ...[
          const SizedBox(height: 12),
          _EpisodeCard(
            episode: nextEpisode!,
            headerLabel: 'Sıradaki Bölüm',
            headerIcon: Icons.upcoming_outlined,
            accent: true,
          ),
        ],
      ],
    );
  }
}

class _EpisodeCard extends StatelessWidget {
  const _EpisodeCard({
    required this.episode,
    required this.headerLabel,
    required this.headerIcon,
    this.accent = false,
  });

  final TvEpisode episode;
  final String headerLabel;
  final IconData headerIcon;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final still = movieImageUrl(episode.stillPath, size: 'w780');
    final seasonNo = episode.seasonNumber;
    final episodeNo = episode.episodeNumber;
    final vote = episode.voteAverage;
    final hasVote = vote != null && vote > 0;

    return Container(
      decoration: BoxDecoration(
        color: context.scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: accent
              ? context.scheme.primary.withValues(alpha: 0.45)
              : context.scheme.outlineVariant.withValues(alpha: 0.40),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (still != null)
            SizedBox(
              height: 148,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    still,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Container(color: movieImageScrim),
                  ),
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: accent
                            ? context.scheme.primary
                            : Colors.black.withValues(alpha: 0.65),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            headerIcon,
                            size: 12,
                            color: accent
                                ? context.scheme.onPrimary
                                : movieOnImage,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            headerLabel,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: accent
                                  ? context.scheme.onPrimary
                                  : movieOnImage,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            )
          else
            Container(
              height: 44,
              width: double.infinity,
              color: context.scheme.surfaceContainerLow,
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  Icon(headerIcon, size: 14, color: context.scheme.primary),
                  const SizedBox(width: 6),
                  Text(
                    headerLabel,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: context.scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'S${seasonNo ?? '—'} • B${episodeNo ?? '—'}',
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: context.scheme.primary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        episode.name ?? 'İsimsiz bölüm',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: context.scheme.onSurface,
                        ),
                      ),
                    ),
                    if (hasVote) ...[
                      const SizedBox(width: 6),
                      Icon(Icons.star, size: 14, color: context.scheme.secondary),
                      const SizedBox(width: 2),
                      Text(
                        movieFormatDecimal(vote, decimals: 1),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: context.scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
                if (episode.airDate != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Yayın: ${movieFormatDate(episode.airDate, pattern: 'd MMMM yyyy')}'
                    '${episode.runtime != null && episode.runtime! > 0 ? ' • ${movieFormatRuntime(episode.runtime)}' : ''}',
                    style: TextStyle(
                      fontSize: 12,
                      color: context.scheme.onSurfaceVariant,
                    ),
                  ),
                ],
                if (episode.overview?.trim().isNotEmpty == true) ...[
                  const SizedBox(height: 6),
                  Text(
                    episode.overview!.trim(),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.4,
                      color: context.scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
