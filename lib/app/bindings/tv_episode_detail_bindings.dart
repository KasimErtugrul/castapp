import 'package:get/get.dart';

import '../../presentations/controllers/tv_episode_detail_controller.dart';

/// Her (dizi, sezon, bölüm) üçlüsü için AYRI bir controller örneği kaydeder
/// (dizi id'si + sezon numarası + bölüm numarası GetX tag'i olarak
/// kullanılır). Böylece A bölümünden B bölümüne geçişte:
/// - B'nin kendi controller'ı boş başlar; B yüklenene kadar ekranda
///   CircularProgressIndicator görünür, A'nın verisi bir anlığına bile
///   gösterilmez.
/// - B'den geri dönüldüğünde A'nın sayfası kendi bölümünün verisini
///   göstermeye devam eder (B'nin verisiyle karışmaz).
class TvEpisodeDetailBindings extends Bindings {
  @override
  void dependencies() {
    final seriesId = int.tryParse(Get.parameters['seriesId'] ?? '') ?? 0;
    final seasonNumber = int.tryParse(Get.parameters['seasonNumber'] ?? '') ?? 0;
    final episodeNumber = int.tryParse(Get.parameters['episodeNumber'] ?? '') ?? 0;
    final tag = TvEpisodeDetailController.tagFor(
      seriesId,
      seasonNumber,
      episodeNumber,
    );

    if (!Get.isRegistered<TvEpisodeDetailController>(tag: tag)) {
      Get.lazyPut<TvEpisodeDetailController>(
        () => TvEpisodeDetailController(Get.find()),
        tag: tag,
      );
    }
  }
}
