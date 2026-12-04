// lib/presentations/controllers/genre_movies_controller.dart
// Tür filmleri controller'ı: TMDB discover/movie?with_genres ile sayfa
// sayfa (20'li) film listesi çeker; sonsuz kaydırma için sayfa durumu tutar.
import 'package:get/get.dart';

import '../../data/models/common_title_model.dart';
import '../../data/models/genre_movies_model.dart';
import '../../domain/repository/person_list_repository.dart';

class GenreMoviesController extends GetxController {
  final PersonListRepository repository;

  GenreMoviesController({required this.repository});

  final RxInt activeGenreId = 0.obs;
  final RxList<CommonTitleModel> movies = <CommonTitleModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isLoadingMore = false.obs;
  final RxString errorMessage = ''.obs;
  final RxBool hasMore = false.obs;

  int _nextPage = 1;
  int _totalPages = 1;
  final Set<int> _seenIds = {};

  /// Yeni bir tür için sayfayı sıfırlayıp ilk sayfayı çeker.
  /// Aynı tür zaten yüklüyse / yükleniyorsa dokunmaz.
  Future<void> startForGenre(int genreId) async {
    if (genreId <= 0) return;
    final sameGenre = activeGenreId.value == genreId;
    if (isLoading.value && sameGenre) return;
    if (sameGenre &&
        movies.isNotEmpty &&
        errorMessage.value.isEmpty) {
      return;
    }

    activeGenreId.value = genreId;
    _reset();
    isLoading.value = true;
    errorMessage.value = '';

    try {
      final pageModel = await repository.getMoviesByGenre(genreId, 1);
      _absorb(pageModel);
    } catch (e) {
      errorMessage.value = 'Failed to fetch genre movies: $e';
    } finally {
      isLoading.value = false;
    }
  }

  /// Sonsuz kaydırma: bir sonraki sayfayı çeker ve listeye ekler.
  Future<void> loadNextPage() async {
    final genreId = activeGenreId.value;
    if (genreId <= 0 ||
        isLoading.value ||
        isLoadingMore.value ||
        !hasMore.value) {
      return;
    }

    isLoadingMore.value = true;
    try {
      final pageModel = await repository.getMoviesByGenre(genreId, _nextPage);
      _absorb(pageModel);
    } catch (e) {
      Get.snackbar(
        'Hata',
        'Sonraki sayfa yüklenemedi, tekrar kaydırın.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoadingMore.value = false;
    }
  }

  /// Pull-to-refresh: listeyi sıfırlayıp ilk sayfayı yeniden çeker.
  Future<void> refresh() async {
    final genreId = activeGenreId.value;
    if (genreId <= 0 || isLoading.value) return;
    _reset();
    await startForGenre(genreId);
  }

  /// Hata sonrası "Tekrar Dene".
  Future<void> retryStart() async {
    errorMessage.value = '';
    await startForGenre(activeGenreId.value);
  }

  void _reset() {
    movies.clear();
    _seenIds.clear();
    _nextPage = 1;
    _totalPages = 1;
    hasMore.value = false;
  }

  void _absorb(GenreMoviesModel model) {
    for (final item in model.results) {
      if (_seenIds.add(item.titleId)) movies.add(item);
    }
    _totalPages = model.totalPages;
    _nextPage = model.page + 1;
    hasMore.value = _nextPage <= _totalPages;
  }
}
