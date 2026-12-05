// lib/presentations/controllers/upcoming_movies_controller.dart
// "Gelecek Filmler" bölümü: TMDB discover ile bugünden itibaren vizyona
// girecek Türk filmleri. Ana sayfa Yerli tabında tek kez yüklenir; pull-to-
// refresh akışından bağımsızdır (Supabase sayfalamasıyla karışmaz).
import 'package:get/get.dart';

import '../../data/models/common_title_model.dart';
import '../../domain/repository/person_list_repository.dart';

class UpcomingMoviesController extends GetxController {
  UpcomingMoviesController(this._repository);

  final PersonListRepository _repository;

  final RxList<CommonTitleModel> movies = <CommonTitleModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool hasError = false.obs;

  /// İstek yalnızca bir kez atılır (ListView itemBuilder içinde de
  /// çağrılsa tekrar istek göndermez).
  bool _requested = false;

  /// Bölüm ilk kez ekrana gelince çağrılır; zaten yüklenmişse dokunmaz.
  Future<void> ensureLoaded() async {
    if (_requested || isLoading.value) return;
    _requested = true;

    isLoading.value = true;
    hasError.value = false;

    try {
      final result = await _repository.getUpcomingTurkishMovies(1);
      movies.assignAll(result.results);
    } catch (_) {
      hasError.value = true;
    } finally {
      isLoading.value = false;
    }
  }

  /// Hata durumunda "Tekrar dene".
  Future<void> retry() async {
    _requested = false;
    await ensureLoaded();
  }
}
