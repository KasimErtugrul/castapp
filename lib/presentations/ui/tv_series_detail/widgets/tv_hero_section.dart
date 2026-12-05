// lib/presentations/ui/tv_series_detail/widgets/tv_hero_section.dart
// Dizi detayı üst bölümü: backdrop + poster + başlık + meta + puan + türler.
// Film hero bölümünün (hero_section.dart) diziye uyarlanmış hâli.
import 'package:flutter/material.dart';

import '../../../../app/theme/theme_extensions.dart';
import '../../../../data/models/movie_detail_model.dart';
import '../../../../data/models/tv_series_detail_model.dart';
import '../../movie_detail/movie_detail_helpers.dart';

class TvHeroSection extends StatelessWidget {
  const TvHeroSection({
    super.key,
    required this.series,
    required this.displayTitle,
    required this.heroTitleKey,
    this.onWatchTrailer,
  });

  final TvSeriesDetailModel series;
  final String displayTitle;
  final Key? heroTitleKey;

  /// Verilirse "Fragman" butonu gösterilir (sayfa tarafı dizide fragman
  /// olup olmadığını kontrol ederek callback verir).
  final VoidCallback? onWatchTrailer;

  @override
  Widget build(BuildContext context) {
    final backdrop = movieImageUrl(series.backdropPath, size: 'w780');
    final poster = movieImageUrl(series.posterPath, size: 'w342');
    final hasOriginalTitle =
        series.originalName != null &&
        series.originalName!.trim().isNotEmpty &&
        series.originalName!.trim() != displayTitle;
    final hasTagline =
        series.tagline != null && series.tagline!.trim().isNotEmpty;
    final genres = series.genres ?? const <Genre>[];

    final runtime = (series.episodeRunTime != null &&
            series.episodeRunTime!.isNotEmpty)
        ? series.episodeRunTime!.first
        : null;
    final seasonCount = series.numberOfSeasons ?? 0;
    final episodeCount = series.numberOfEpisodes ?? 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 224,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (backdrop != null)
                Image.network(
                  backdrop,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Container(color: movieImageScrim),
                )
              else
                Container(color: movieImageScrim),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      movieImageScrim.withValues(alpha: 0.70),
                      Colors.transparent,
                      movieImageScrim.withValues(alpha: 0.90),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        Transform.translate(
          offset: const Offset(0, -24),
          child: Container(
            decoration: BoxDecoration(
              color: context.scheme.surface,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Transform.translate(
                      offset: const Offset(0, -40),
                      child: Container(
                        width: 108,
                        height: 162,
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: context.scheme.surfaceContainerLowest,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x26000000),
                              blurRadius: 14,
                              offset: Offset(0, 6),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: SizedBox.expand(
                            child: poster != null
                                ? Image.network(
                                    poster,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, _, _) =>
                                        _posterFallback(context),
                                  )
                                : _posterFallback(context),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                if (series.status != null &&
                                    series.status!.trim().isNotEmpty)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: context.scheme.primary,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      series.status!.trim(),
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: context.scheme.onPrimary,
                                      ),
                                    ),
                                  ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: context.scheme.surfaceContainer,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    (series.type != null &&
                                            series.type!.trim().isNotEmpty)
                                        ? series.type!.trim()
                                        : (series.id != null
                                              ? '#${series.id}'
                                              : 'Dizi'),
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w500,
                                      color: context.scheme.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              key: heroTitleKey,
                              displayTitle,
                              style: TextStyle(
                                fontSize: 26,
                                height: 1.2,
                                letterSpacing: -0.25,
                                fontWeight: FontWeight.w700,
                                color: context.scheme.onSurface,
                              ),
                            ),
                            if (hasOriginalTitle) ...[
                              const SizedBox(height: 2),
                              Text(
                                series.originalName!.trim(),
                                style: TextStyle(
                                  fontSize: 12,
                                  color: context.scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                if (hasTagline) ...[
                  Text(
                    '“${series.tagline!.trim()}”',
                    style: TextStyle(
                      fontSize: 14,
                      fontStyle: FontStyle.italic,
                      color: context.scheme.primary,
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    _metaInline(
                      context,
                      icon: Icons.calendar_today,
                      text: movieFormatDate(series.firstAirDate),
                    ),
                    Text(
                      '•',
                      style: TextStyle(color: context.scheme.onSurfaceVariant),
                    ),
                    _metaInline(
                      context,
                      icon: Icons.tv_outlined,
                      text: '$seasonCount Sezon • $episodeCount Bölüm',
                    ),
                    Text(
                      '•',
                      style: TextStyle(color: context.scheme.onSurfaceVariant),
                    ),
                    _metaInline(
                      context,
                      icon: Icons.schedule,
                      text: movieFormatRuntime(runtime),
                    ),
                    Text(
                      '•',
                      style: TextStyle(color: context.scheme.onSurfaceVariant),
                    ),
                    _metaInline(
                      context,
                      icon: Icons.shield,
                      text: (series.adult ?? false)
                          ? 'Yetişkin İçerik Etiketli'
                          : 'Yetişkin İçerik Yok',
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _buildScoreBox(context),
                if (genres.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: genres.map((g) {
                      return Material(
                        color: context.scheme.surfaceContainerLow,
                        shape: StadiumBorder(
                          side: BorderSide(
                            color: context.scheme.outlineVariant
                                .withValues(alpha: 0.60),
                          ),
                        ),
                        child: InkWell(
                          customBorder: const StadiumBorder(),
                          onTap: null,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 5,
                            ),
                            child: Text(
                              g.name ?? '—',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: context.scheme.onSurface,
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildScoreBox(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: context.scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: context.scheme.outlineVariant.withValues(alpha: 0.40),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(Icons.star, size: 22, color: context.scheme.secondary),
              const SizedBox(width: 6),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text.rich(
                    TextSpan(
                      text: movieFormatDecimal(series.voteAverage, decimals: 1),
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: context.scheme.onSurface,
                      ),
                      children: [
                        TextSpan(
                          text: ' / 10',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                            color: context.scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '${movieFormatInt(series.voteCount)} oy',
                    style: TextStyle(
                      fontSize: 12,
                      color: context.scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              Container(
                height: 32,
                width: 1,
                margin: const EdgeInsets.symmetric(horizontal: 14),
                color: context.scheme.outlineVariant.withValues(alpha: 0.50),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    movieFormatDecimal(series.popularity, decimals: 1),
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: context.scheme.onSurface,
                    ),
                  ),
                  Text(
                    'Popülerlik',
                    style: TextStyle(
                      fontSize: 12,
                      color: context.scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
          if (onWatchTrailer != null)
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: context.scheme.primary,
                foregroundColor: context.scheme.onPrimary,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                shape: const StadiumBorder(),
              ),
              onPressed: onWatchTrailer,
              icon: const Icon(Icons.play_arrow, size: 18),
              label: const Text(
                'Fragman',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _posterFallback(BuildContext context) {
    return Container(
      color: context.scheme.surfaceContainerHighest,
      alignment: Alignment.center,
      child: Icon(Icons.tv_outlined, color: context.scheme.onSurfaceVariant),
    );
  }

  Widget _metaInline(
    BuildContext context, {
    required IconData icon,
    required String text,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: context.scheme.primary),
        const SizedBox(width: 4),
        Text(
          text,
          style: TextStyle(
            fontSize: 12,
            color: context.scheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
