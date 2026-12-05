// lib/presentations/controllers/movie_analysis_controller.dart
import 'package:get/get.dart';

import '../../data/datasource/remote/movie_analysis_service.dart';
import '../../data/models/movie_analysis_result.dart';
import '../../data/models/movie_detail_model.dart';

class MovieAnalysisController extends GetxController {
  MovieAnalysisController({
    required this.movie,
    required MovieAnalysisService service,
  }) : _service = service;

  final MovieDetailModel movie;
  final MovieAnalysisService _service;

  /// Film başına ayrı controller örneği için GetX tag'i.
  static String tagFor(int movieId) => 'movieAnalysis_$movieId';

  final Rx<MovieAnalysisResult?> result = Rx<MovieAnalysisResult?>(null);
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  Future<void> analyze() async {
    if (isLoading.value) return;

    isLoading.value = true;
    errorMessage.value = '';

    try {
      result.value = await _service.analyzeMovie(movie);
    } on MovieAnalysisException catch (e) {
      errorMessage.value = e.message;
    } catch (_) {
      errorMessage.value = 'Bir sorun oluştu. Lütfen tekrar deneyin.';
    } finally {
      isLoading.value = false;
    }
  }
}
