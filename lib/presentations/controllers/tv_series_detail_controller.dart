import 'package:get/get.dart';

import '../../data/models/tv_series_detail_model.dart';
import '../../domain/repository/person_list_repository.dart';

class TvSeriesDetailController extends GetxController {
  final PersonListRepository _personListRepository;

  TvSeriesDetailController(this._personListRepository);

  /// Dizi başına ayrı controller örneği için GetX tag'i.
  /// Her dizi detay sayfası kendi id'sine ait controller'ı bulur; böylece
  /// A dizisinden B dizisine geçerken B'nin verisi boş başlar ve ekranda
  /// yükleme göstergesi görünür, A'nın verisi asla gösterilmez.
  static String tagFor(int seriesId) => 'tvSeriesDetail_$seriesId';

  final Rx<TvSeriesDetailModel?> seriesDetail = Rx<TvSeriesDetailModel?>(null);
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  Future<void> fetchTvSeriesDetails(int seriesId) async {
    isLoading.value = true;
    errorMessage.value = '';

    try {
      final details = await _personListRepository.getTvSeriesDetails(seriesId);
      seriesDetail.value = details;
    } catch (e) {
      errorMessage.value = 'Failed to fetch tv series details: $e';
    } finally {
      isLoading.value = false;
    }
  }
}
