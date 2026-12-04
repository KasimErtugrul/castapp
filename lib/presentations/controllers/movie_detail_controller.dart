import 'dart:async';

import 'package:get/get.dart';

import '../../data/models/movie_detail_all_lang_videos_model.dart';
import '../../data/models/movie_detail_model.dart';
import '../../domain/repository/person_list_repository.dart';

class MovieDetailController extends GetxController {
  final PersonListRepository _personListRepository;

  MovieDetailController(this._personListRepository);

  /// Film başına ayrı controller örneği için GetX tag'i.
  /// Her film detay sayfası kendi id'sine ait controller'ı bulur; böylece
  /// A filminden B filmine geçerken B'nin verisi boş başlar ve ekranda
  /// yükleme göstergesi görünür, A'nın verisi asla gösterilmez.
  static String tagFor(int movieId) => 'movieDetail_$movieId';

  final Rx<MovieDetailModel?> movieDetail = Rx<MovieDetailModel?>(null);
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  final Rx<MovieDetailVideosAllLangVideosModel?> allLangVideos =
      Rx<MovieDetailVideosAllLangVideosModel?>(null);
  final RxBool isAllLangVideosLoading = false.obs;
  final RxString allLangVideosErrorMessage = ''.obs;

  Future<void> fetchMovieDetails(int movieId) async {
    isLoading.value = true;
    errorMessage.value = '';

    try {
      final details = await _personListRepository.getMovieDetails(movieId);
      movieDetail.value = details;
      // Ana detay geldikten sonra diğer dillerdeki videoları da iste;
      // bu istek ana yükleme göstergesini bloklamaz (arka planda tamamlanır).
      unawaited(
        fetchMovieDetailsAllLangVideos(
          movieId,
          originalLanguage: details.originalLanguage,
        ),
      );
    } catch (e) {
      errorMessage.value = 'Failed to fetch movie details: $e';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchMovieDetailsAllLangVideos(
    int movieId, {
    String? originalLanguage,
  }) async {
    isAllLangVideosLoading.value = true;
    allLangVideosErrorMessage.value = '';

    try {
      final videos = await _personListRepository.getMovieDetailsAllLangVideos(
        movieId,
        originalLanguage: originalLanguage,
      );
      allLangVideos.value = videos;
    } catch (e) {
      allLangVideosErrorMessage.value =
          'Failed to fetch movie details all lang videos: $e';
    } finally {
      isAllLangVideosLoading.value = false;
    }
  }

  /// Sekmede gösterilecek birleşik video listesi: önce Türkçe videolar
  /// (detay isteğinden gelenler), ardından diğer dillerdeki videolar
  /// (aynı video iki listede de varsa tekrar edilmez).
  List<MovieDetailResult> get combinedVideos {
    final trVideos =
        movieDetail.value?.videos?.results ?? const <MovieDetailResult>[];
    final otherVideos =
        allLangVideos.value?.results ?? const <MovieDetailResult>[];

    final seen = <String>{};
    String dedupKey(MovieDetailResult v) =>
        v.id ?? v.key ?? v.name ?? v.publishedAt?.toIso8601String() ?? '';

    final merged = <MovieDetailResult>[];
    for (final video in trVideos) {
      final key = dedupKey(video);
      if (key.isEmpty || seen.contains(key)) continue;
      seen.add(key);
      merged.add(video);
    }
    for (final video in otherVideos) {
      final key = dedupKey(video);
      if (key.isEmpty || seen.contains(key)) continue;
      seen.add(key);
      merged.add(video);
    }
    return merged;
  }
}
