import 'package:get/get.dart';

import '../../data/models/tv_episode_detail_model.dart';
import '../../domain/repository/person_list_repository.dart';

class TvEpisodeDetailController extends GetxController {
  final PersonListRepository _personListRepository;

  TvEpisodeDetailController(this._personListRepository);

  /// Her (dizi, sezon, bölüm) üçlüsü için ayrı controller örneği için GetX
  /// tag'i. Her bölüm detay sayfası kendi id üçlüsüne ait controller'ı bulur;
  /// böylece A bölümünden B bölümüne geçerken B'nin verisi boş başlar ve
  /// ekranda yükleme göstergesi görünür, önceki bölümün verisi asla
  /// gösterilmez.
  static String tagFor(int seriesId, int seasonNumber, int episodeNumber) =>
      'tvEpisodeDetail_${seriesId}_s${seasonNumber}_e$episodeNumber';

  final Rx<TvEpisodeDetailModel?> episodeDetail =
      Rx<TvEpisodeDetailModel?>(null);
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  Future<void> fetchTvEpisodeDetails(
    int seriesId,
    int seasonNumber,
    int episodeNumber,
  ) async {
    isLoading.value = true;
    errorMessage.value = '';

    try {
      final details = await _personListRepository.getTvEpisodeDetails(
        seriesId,
        seasonNumber,
        episodeNumber,
      );
      episodeDetail.value = details;
    } catch (e) {
      errorMessage.value = 'Failed to fetch tv episode details: $e';
    } finally {
      isLoading.value = false;
    }
  }
}
