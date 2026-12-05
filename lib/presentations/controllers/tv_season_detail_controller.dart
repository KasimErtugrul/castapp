import 'package:get/get.dart';

import '../../data/models/tv_season_detail_model.dart';
import '../../domain/repository/person_list_repository.dart';

class TvSeasonDetailController extends GetxController {
  final PersonListRepository _personListRepository;

  TvSeasonDetailController(this._personListRepository);

  /// Her (dizi, sezon) çifti için ayrı controller örneği için GetX tag'i.
  /// Her sezon detay sayfası kendi id çiftine ait controller'ı bulur; böylece
  /// A sezonundan B sezonuna geçerken B'nin verisi boş başlar ve ekranda
  /// yükleme göstergesi görünür, önceki sezonun verisi asla gösterilmez.
  static String tagFor(int seriesId, int seasonNumber) =>
      'tvSeasonDetail_${seriesId}_s$seasonNumber';

  final Rx<TvSeasonDetailModel?> seasonDetail = Rx<TvSeasonDetailModel?>(null);
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  Future<void> fetchTvSeasonDetails(int seriesId, int seasonNumber) async {
    isLoading.value = true;
    errorMessage.value = '';

    try {
      final details = await _personListRepository.getTvSeasonDetails(
        seriesId,
        seasonNumber,
      );
      seasonDetail.value = details;
    } catch (e) {
      errorMessage.value = 'Failed to fetch tv season details: $e';
    } finally {
      isLoading.value = false;
    }
  }
}
