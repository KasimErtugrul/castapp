// lib/presentations/ui/tv_season_detail/widgets/tv_season_episodes_section.dart
// Sezonun bölüm listesi: kare görseli + numara + ad + tarih/süre/puan +
// açılır özet + konuk oyuncular. Kartına basınca özet açılıp kapanır;
// sağdaki ok butonuna (veya kare görseline) basınca bölüm detayı sayfası
// açılır.
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../app/theme/theme_extensions.dart';
import '../../../../app/settings/settings_service.dart';
import '../../../../data/models/tv_season_detail_model.dart';
import '../../common/tmdb_image.dart';
import '../../movie_detail/movie_detail_helpers.dart';

class TvSeasonEpisodesSection extends StatelessWidget {
  const TvSeasonEpisodesSection({
    super.key,
    required this.episodes,
    this.seriesId,
    this.seasonNumber,
  });

  final List<TvSeasonEpisode> episodes;

  /// Verilirse bölüm kartlarında "bölüm detayına git" oku gösterilir ve
  /// basınca /tvEpisodeDetail rotasına yönlendirilir.
  final int? seriesId;
  final int? seasonNumber;

  bool get _canOpenDetail =>
      seriesId != null && seriesId! > 0 && seasonNumber != null;

  void _openEpisodeDetail(TvSeasonEpisode episode) {
    final episodeNumber = episode.episodeNumber;
    if (!_canOpenDetail || episodeNumber == null || episodeNumber <= 0) {
      return;
    }

    Get.toNamed(
      '${AppRoutes.tvEpisodeDetail}'
      '?seriesId=$seriesId'
      '&seasonNumber=$seasonNumber'
      '&episodeNumber=$episodeNumber',
      arguments: <String, Object?>{
        'seriesId': seriesId,
        'seasonNumber': seasonNumber,
        'episodeNumber': episodeNumber,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (episodes.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Bölümler (${episodes.length})',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: context.scheme.onSurface,
          ),
        ),
        const SizedBox(height: 12),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: episodes.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final episode = episodes[index];
            return _EpisodeCard(
              episode: episode,
              canOpenDetail:
                  _canOpenDetail && (episode.episodeNumber ?? 0) > 0,
              onOpenDetail: () => _openEpisodeDetail(episode),
            );
          },
        ),
      ],
    );
  }
}

class _EpisodeCard extends StatefulWidget {
  const _EpisodeCard({
    required this.episode,
    required this.canOpenDetail,
    required this.onOpenDetail,
  });

  final TvSeasonEpisode episode;

  /// Bölüm detayı sayfasına geçiş mümkün mü (dizi id'si + sezon no +
  /// bölüm no biliniyor mu).
  final bool canOpenDetail;
  final VoidCallback onOpenDetail;

  @override
  State<_EpisodeCard> createState() => _EpisodeCardState();
}

class _EpisodeCardState extends State<_EpisodeCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final ep = widget.episode;
    final number = ep.episodeNumber ?? 0;
    final name = (ep.name?.trim().isNotEmpty == true)
        ? ep.name!.trim()
        : '$number. Bölüm';
    final overview = ep.overview?.trim() ?? '';
    final hasOverview = overview.isNotEmpty;
    final guests = ep.guestStars ?? const <TvSeasonGuestStar>[];
    final vote = ep.voteAverage;
    final hasVote = vote != null && vote > 0;
    final episodeType = ep.episodeType?.trim().toLowerCase();

    return Container(
      decoration: BoxDecoration(
        color: context.scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: context.scheme.outlineVariant.withValues(alpha: 0.40),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: (hasOverview || guests.isNotEmpty)
            ? () => setState(() => _expanded = !_expanded)
            : null,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: GestureDetector(
                      onTap: widget.canOpenDetail
                          ? widget.onOpenDetail
                          : null,
                      child: SizedBox(
                        width: 120,
                        height: 68,
                        child: TmdbImage(
                          path: ep.stillPath,
                          size: 'w300',
                          icon: Icons.tv_outlined,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$number. BÖLÜM',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.4,
                            color: context.scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: context.scheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 10,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            if (ep.airDate != null)
                              Text(
                                movieFormatDate(ep.airDate),
                                style: TextStyle(
                                  fontSize: 12,
                                  color: context.scheme.onSurfaceVariant,
                                ),
                              ),
                            if ((ep.runtime ?? 0) > 0)
                              Text(
                                movieFormatRuntime(ep.runtime),
                                style: TextStyle(
                                  fontSize: 12,
                                  color: context.scheme.onSurfaceVariant,
                                ),
                              ),
                            if (hasVote)
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.star_rounded,
                                    size: 15,
                                    color: Colors.amber,
                                  ),
                                  const SizedBox(width: 2),
                                  Text(
                                    movieFormatDecimal(vote, decimals: 1),
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: context.scheme.onSurface,
                                    ),
                                  ),
                                ],
                              ),
                            if (episodeType != null &&
                                episodeType.isNotEmpty &&
                                episodeType != 'standard')
                              Text(
                                episodeType.toUpperCase(),
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.4,
                                  color: context.scheme.onSurfaceVariant,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (widget.canOpenDetail)
                    IconButton(
                      tooltip: 'Bölüm detayına git',
                      icon: Icon(
                        Icons.chevron_right_rounded,
                        color: context.scheme.onSurfaceVariant,
                      ),
                      onPressed: widget.onOpenDetail,
                    ),
                ],
              ),
              if (hasOverview || guests.isNotEmpty) ...[
                const SizedBox(height: 10),
                AnimatedCrossFade(
                  duration: appMotion(180),
                  crossFadeState: _expanded
                      ? CrossFadeState.showSecond
                      : CrossFadeState.showFirst,
                  firstChild: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (hasOverview)
                        Text(
                          overview,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            height: 1.4,
                            color: context.scheme.onSurfaceVariant,
                          ),
                        ),
                      if (guests.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          '${guests.length} konuk oyuncu — görmek için dokun',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: context.scheme.primary,
                          ),
                        ),
                      ],
                    ],
                  ),
                  secondChild: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (hasOverview)
                        Text(
                          overview,
                          style: TextStyle(
                            fontSize: 13,
                            height: 1.4,
                            color: context.scheme.onSurfaceVariant,
                          ),
                        ),
                      if (guests.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Text(
                          'Konuk Oyuncular',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: context.scheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            for (final g in guests)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: context.scheme.surfaceContainerHigh,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  (g.name?.trim().isNotEmpty == true)
                                      ? (g.character?.trim().isNotEmpty == true
                                            ? '${g.name} — ${g.character}'
                                            : g.name!)
                                      : 'Bilinmeyen',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: context.scheme.onSurfaceVariant,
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
            ],
          ),
        ),
      ),
    );
  }
}
