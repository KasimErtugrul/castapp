// lib/presentations/ui/movie_analysis/movie_analysis_page.dart
// Psikoteknik film analizi sayfası: film detayından "Analiz Yap" ile açılır,
// Supabase Edge Function üzerinden Gemini analizini getirip gösterir.
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/theme_extensions.dart';
import '../../../app/utils/page_history_service.dart';
import '../../../data/models/movie_analysis_result.dart';
import '../../../data/models/movie_detail_model.dart';
import '../../controllers/movie_analysis_controller.dart';
import '../common/error_view.dart';
import '../movie_detail/movie_detail_helpers.dart';
import 'analysis_markdown.dart';

class MovieAnalysisPage extends StatefulWidget {
  const MovieAnalysisPage({super.key, required this.movieId});

  final int movieId;

  @override
  State<MovieAnalysisPage> createState() => _MovieAnalysisPageState();
}

class _MovieAnalysisPageState extends State<MovieAnalysisPage> {
  MovieAnalysisController? _controller;

  @override
  void initState() {
    super.initState();
    final tag = MovieAnalysisController.tagFor(widget.movieId);
    if (Get.isRegistered<MovieAnalysisController>(tag: tag)) {
      final controller = Get.find<MovieAnalysisController>(tag: tag);
      _controller = controller;
      // isLoading ilk build'den önce true olur; yükleme ekranı en baştan görünür.
      if (controller.result.value == null && !controller.isLoading.value) {
        controller.analyze();
      }
    }
  }

  String _titleOf(MovieDetailModel movie) {
    final title = movie.title?.trim();
    if (title != null && title.isNotEmpty) return title;
    final original = movie.originalTitle?.trim();
    if (original != null && original.isNotEmpty) return original;
    return 'Adsız Yapım';
  }

  void _registerInHistory(MovieDetailModel movie) {
    if (!Get.isRegistered<PageHistoryService>()) return;
    final imageUrl = (movie.backdropPath?.trim().isNotEmpty == true)
        ? movieImageUrl(movie.backdropPath, size: 'w780')
        : movieImageUrl(movie.posterPath, size: 'w342');
    Get.find<PageHistoryService>().upsertMeta(
      context,
      title: _titleOf(movie),
      subtitle: 'Psikoteknik Analiz',
      imageUrl: imageUrl,
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;

    if (controller == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Psikoteknik Analiz')),
        body: const ErrorView(
          message: 'Analiz sayfası açılamadı. Film detayından tekrar deneyin.',
        ),
      );
    }

    final movie = controller.movie;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _registerInHistory(movie);
    });

    return Scaffold(
      backgroundColor: context.scheme.surface,
      appBar: AppBar(
        backgroundColor: context.scheme.surface,
        surfaceTintColor: Colors.transparent,
        title: const Text('Psikoteknik Analiz'),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const _LoadingView();
        }

        final result = controller.result.value;
        if (result == null) {
          return ErrorView(
            message: controller.errorMessage.value.isNotEmpty
                ? controller.errorMessage.value
                : 'Analiz alınamadı.',
            icon: Icons.psychology_alt_outlined,
            onRetry: controller.analyze,
          );
        }

        return _AnalysisContent(movie: movie, result: result);
      }),
    );
  }
}

class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: context.scheme.primary),
            const SizedBox(height: 20),
            Text(
              'Psikoteknik analiz hazırlanıyor...',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: context.scheme.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Bu film için ilk kez analiz oluşturuluyorsa birkaç on saniye '
              'sürebilir. Sonraki açılışlar anında gelir.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                height: 1.4,
                color: context.scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AnalysisContent extends StatelessWidget {
  const _AnalysisContent({required this.movie, required this.result});

  final MovieDetailModel movie;
  final MovieAnalysisResult result;

  @override
  Widget build(BuildContext context) {
    final title = (movie.title?.trim().isNotEmpty == true)
        ? movie.title!.trim()
        : (movie.originalTitle?.trim() ?? 'Adsız Yapım');
    final posterUrl = movieImageUrl(movie.posterPath, size: 'w185');
    final year = movie.releaseDate?.year;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: context.scheme.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: context.scheme.outlineVariant.withValues(alpha: 0.40),
              ),
            ),
            child: Row(
              children: [
                if (posterUrl != null)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      posterUrl,
                      width: 56,
                      height: 84,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) =>
                          const SizedBox(width: 56, height: 84),
                    ),
                  ),
                if (posterUrl != null) const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: context.scheme.onSurface,
                        ),
                      ),
                      if (year != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          '$year',
                          style: TextStyle(
                            fontSize: 13,
                            color: context.scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: context.scheme.primaryContainer,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          result.cached
                              ? 'Kayıtlı analiz'
                              : 'Yeni oluşturuldu',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: context.scheme.onPrimaryContainer,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          AnalysisMarkdown(text: result.analysis),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.auto_awesome,
                size: 14,
                color: context.scheme.onSurfaceVariant,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Bu analiz yapay zekâ ile üretilmiştir; yorum niteliğindedir '
                  've hata içerebilir.',
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.4,
                    color: context.scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
