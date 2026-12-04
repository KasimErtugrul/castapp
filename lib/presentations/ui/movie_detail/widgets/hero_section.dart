// lib/presentations/ui/movie_detail/widgets/hero_section.dart
// Film detayı üst bölümü: backdrop + poster + başlık + meta + puan + türler.
// Tür kartlarına basınca (onGenreTap verilmişse) o türün filmleri açılır.
import 'package:flutter/material.dart';

import '../../../../app/theme/theme_extensions.dart';
import '../../../../data/models/movie_detail_model.dart';
import '../movie_detail_helpers.dart';

class MovieHeroSection extends StatelessWidget {
  const MovieHeroSection({
    super.key,
    required this.movie,
    required this.displayTitle,
    required this.heroTitleKey,
    required this.primaryCert,
    this.onWatchTrailer,
    this.onGenreTap,
  });

  final MovieDetailModel movie;
  final String displayTitle;
  final Key? heroTitleKey;
  final String? primaryCert;
  final VoidCallback? onWatchTrailer;

  /// Verilirse tür kartına basınca bu callback çağrılır (tür filmleri
  /// sayfasına geçiş). id'si olmayan tür kartları tıklanamaz.
  final void Function(Genre genre)? onGenreTap;

  @override
  Widget build(BuildContext context) {
    final backdrop = movieImageUrl(movie.backdropPath, size: 'w780');
    final poster = movieImageUrl(movie.posterPath, size: 'w342');
    final hasOriginalTitle =
        movie.originalTitle != null &&
        movie.originalTitle!.trim().isNotEmpty &&
        movie.originalTitle!.trim() != displayTitle;
    final hasTagline =
        movie.tagline != null && movie.tagline!.trim().isNotEmpty;
    final hasAdultOrSoftcore =
        (movie.adult ?? false) || (movie.softcore ?? false);
    final genres = movie.genres ?? const <Genre>[];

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
                  errorBuilder: (_, _, _) =>
                      Container(color: movieImageScrim),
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
                                if (movie.status != null &&
                                    movie.status!.trim().isNotEmpty)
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
                                      movie.status!.trim(),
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
                                    primaryCert ??
                                        (movie.id != null
                                            ? '#${movie.id}'
                                            : 'Yapım'),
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
                                movie.originalTitle!.trim(),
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
                    '“${movie.tagline!.trim()}”',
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
                      text: movieFormatDate(movie.releaseDate),
                    ),
                    Text('•', style: TextStyle(color: context.scheme.onSurfaceVariant)),
                    _metaInline(
                      context,
                      icon: Icons.schedule,
                      text: movieFormatRuntime(movie.runtime),
                    ),
                    Text('•', style: TextStyle(color: context.scheme.onSurfaceVariant)),
                    _metaInline(
                      context,
                      icon: Icons.shield,
                      text: hasAdultOrSoftcore
                          ? 'Özel İçerik Etiketli'
                          : 'Yetişkin / Softcore İçerik Yok',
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
                      final canTap = g.id != null && onGenreTap != null;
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
                          onTap: canTap ? () => onGenreTap!(g) : null,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 5,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  g.name ?? '—',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: context.scheme.onSurface,
                                  ),
                                ),
                                if (canTap) ...[
                                  const SizedBox(width: 3),
                                  Icon(
                                    Icons.arrow_outward,
                                    size: 11,
                                    color: context.scheme.onSurfaceVariant,
                                  ),
                                ],
                              ],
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
                      text: movieFormatDecimal(
                        movie.voteAverage,
                        decimals: 1,
                      ),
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
                    '${movieFormatInt(movie.voteCount)} oy',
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
                    movieFormatDecimal(movie.popularity, decimals: 1),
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
          if (movie.video == true && onWatchTrailer != null)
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
      child: Icon(Icons.movie_outlined, color: context.scheme.onSurfaceVariant),
    );
  }

  Widget _metaInline(BuildContext context, {required IconData icon, required String text}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: context.scheme.primary),
        const SizedBox(width: 4),
        Text(
          text,
          style: TextStyle(fontSize: 12, color: context.scheme.onSurfaceVariant),
        ),
      ],
    );
  }
}
