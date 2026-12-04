import 'package:get/get.dart';

import '../../data/models/movie_detail_model.dart';
import '../../domain/repository/person_list_repository.dart';

class MovieDetailController extends GetxController {
  final PersonListRepository _personListRepository;

  MovieDetailController(this._personListRepository);

  final Rx<MovieDetailModel?> movieDetail = Rx<MovieDetailModel?>(null);
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  Future<void> fetchMovieDetails(int movieId) async {
    isLoading.value = true;
    errorMessage.value = '';

    try {
      final details = await _personListRepository.getMovieDetails(movieId);
      movieDetail.value = details;
    } catch (e) {
      errorMessage.value = 'Failed to fetch movie details: $e';
    } finally {
      isLoading.value = false;
    }
  }
}
