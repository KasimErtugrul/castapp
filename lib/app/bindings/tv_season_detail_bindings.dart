import 'package:get/get.dart';

import '../../presentations/controllers/tv_season_detail_controller.dart';

/// Her (dizi, sezon) çifti için AYRI bir controller örneği kaydeder
/// (dizi id'si + sezon numarası GetX tag'i olarak kullanılır). Böylece
/// A sezonundan B sezonuna geçerken:
/// - B'nin kendi controller'ı boş başlar; B yüklenene kadar ekranda
///   CircularProgressIndicator görünür, A'nın verisi bir anlığına bile
///   gösterilmez.
/// - B'den geri dönüldüğünde A'nın sayfası kendi sezonunun verisini
///   göstermeye devam eder (B'nin verisiyle karışmaz).
class TvSeasonDetailBindings extends Bindings {
  @override
  void dependencies() {
    final seriesId = int.tryParse(Get.parameters['seriesId'] ?? '') ?? 0;
    final seasonNumber = int.tryParse(Get.parameters['seasonNumber'] ?? '') ?? 0;
    final tag = TvSeasonDetailController.tagFor(seriesId, seasonNumber);

    if (!Get.isRegistered<TvSeasonDetailController>(tag: tag)) {
      Get.lazyPut<TvSeasonDetailController>(
        () => TvSeasonDetailController(Get.find()),
        tag: tag,
      );
    }
  }
}
