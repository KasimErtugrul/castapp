import 'package:get/get.dart';

import '../../data/datasource/remote/movie_analysis_service.dart';
import '../../data/models/movie_detail_model.dart';
import '../../presentations/controllers/movie_analysis_controller.dart';

/// Analiz sayfası, film detayından `arguments['movie']` ile gelen
/// [MovieDetailModel]'i kullanır (tekrar TMDB isteği atılmaz).
class MovieAnalysisBindings extends Bindings {
  @override
  void dependencies() {
    final movieId = int.tryParse(Get.parameters['movieId'] ?? '') ?? 0;
    final args = Get.arguments;
    final movie = args is Map ? args['movie'] : null;
    if (movieId <= 0 || movie is! MovieDetailModel) return;

    final tag = MovieAnalysisController.tagFor(movieId);
    if (!Get.isRegistered<MovieAnalysisController>(tag: tag)) {
      Get.lazyPut<MovieAnalysisController>(
        () => MovieAnalysisController(
          movie: movie,
          service: MovieAnalysisService(),
        ),
        tag: tag,
      );
    }
  }
}
