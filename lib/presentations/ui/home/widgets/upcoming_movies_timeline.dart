// lib/presentations/ui/home/widgets/upcoming_movies_timeline.dart
// "Gelecek Filmler" bölümü: bugünden itibaren vizyona girecek Türk filmleri.
// Zaman çizgisi görünümü: sürekli yatay bir çizgi üzerinde her filmin
// vizyon tarihi bir nokta (dot) ile işaretlenir; poster kartları yatay
// kaydırılabilir. Yerli tabında 1. Supabase sayfasının hemen altında,
// 2. sayfadan önce gösterilir.
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../../../app/routes/app_routes.dart';
import '../../../../../../../app/theme/theme_extensions.dart';
import '../../../../../../../data/models/common_title_model.dart';
import '../../../controllers/upcoming_movies_controller.dart';
import '../../common/tmdb_image.dart';
import '../../movie_detail/movie_detail_helpers.dart';

class UpcomingMoviesTimeline extends StatefulWidget {
  const UpcomingMoviesTimeline({super.key});

  @override
  State<UpcomingMoviesTimeline> createState() => _UpcomingMoviesTimelineState();
}

class _UpcomingMoviesTimelineState extends State<UpcomingMoviesTimeline> {
  UpcomingMoviesController? _controller;

  @override
  void initState() {
    super.initState();
    if (Get.isRegistered<UpcomingMoviesController>()) {
      _controller = Get.find<UpcomingMoviesController>();
      // Bölüm ilk kez oluştuğunda isteği başlat (idempotent: yalnız bir kez).
      _controller!.ensureLoaded();
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    if (controller == null) return const SizedBox.shrink();

    return Obx(() {
      final movies = controller.movies;
      final isLoading = controller.isLoading.value;
      final hasError = controller.hasError.value;

      if (isLoading && movies.isEmpty) {
        return const SizedBox(
          height: 220,
          child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
        );
      }

      if (hasError && movies.isEmpty) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Row(
            children: [
              Icon(
                Icons.error_outline,
                size: 18,
                color: context.scheme.onSurfaceVariant,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Gelecek filmler yüklenemedi.',
                  style: TextStyle(
                    fontSize: 13,
                    color: context.scheme.onSurfaceVariant,
                  ),
                ),
              ),
              TextButton(
                onPressed: controller.retry,
                child: const Text('Tekrar dene'),
              ),
            ],
          ),
        );
      }

      if (movies.isEmpty) return const SizedBox.shrink();

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Row(
              children: [
                Icon(
                  Icons.upcoming_outlined,
                  size: 20,
                  color: context.scheme.primary,
                ),
                const SizedBox(width: 6),
                Text(
                  'Gelecek Filmler',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: context.scheme.onSurface,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'Yakında vizyonda (${movies.length})',
                  style: TextStyle(
                    fontSize: 12,
                    color: context.scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 312,
            child: Stack(
              children: [
                // Zaman çizgisi: tüm kartların tarih noktalarının içinden
                // geçen sürekli yatay çizgi (nokta merkezi y=25).
                Positioned(
                  top: 24,
                  left: 0,
                  right: 0,
                  child: Container(
                    height: 2,
                    color: context.scheme.outlineVariant.withValues(alpha: 0.6),
                  ),
                ),
                ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  itemCount: movies.length,
                  itemBuilder: (context, index) =>
                      _TimelineCard(movie: movies[index]),
                ),
              ],
            ),
          ),
        ],
      );
    });
  }
}

/// Zaman çizgisindeki tek film kartı: tarih noktası + poster + ad + puan.
class _TimelineCard extends StatelessWidget {
  const _TimelineCard({required this.movie});

  final CommonTitleModel movie;

  void _openDetail() {
    if (movie.titleId <= 0) return;
    Get.toNamed('${AppRoutes.movieDetail}?movieId=${movie.titleId}');
  }

  @override
  Widget build(BuildContext context) {
    final release = movie.releaseDate;
    final dateLabel = release != null
        ? movieFormatDate(release, pattern: 'd MMM')
        : 'Tarih yok';
    final vote = movie.voteAverage;
    final hasVote = vote != null && vote > 0;

    return GestureDetector(
      onTap: _openDetail,
      child: SizedBox(
        width: 132,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Tarih + çizgi üzerindeki nokta (merkez y=25).
              Container(
                height: 22,
                margin: const EdgeInsets.only(top: 14),
                child: Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: context.scheme.primary,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: context.scheme.surface,
                          width: 2,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      dateLabel,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: context.scheme.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: SizedBox(
                  width: 116,
                  height: 174,
                  child: TmdbImage(
                    path: movie.posterPath,
                    size: 'w342',
                    icon: Icons.movie_outlined,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              SizedBox(
                width: 116,
                child: Text(
                  movie.title.isNotEmpty ? movie.title : 'İsimsiz film',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: context.scheme.onSurface,
                    height: 1.2,
                  ),
                ),
              ),
              if (hasVote) ...[
                const SizedBox(height: 3),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.star_rounded,
                      size: 14,
                      color: Colors.amber,
                    ),
                    const SizedBox(width: 2),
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
      ),
    );
  }
}
