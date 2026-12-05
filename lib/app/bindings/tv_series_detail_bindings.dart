import 'package:get/get.dart';

import '../../presentations/controllers/tv_series_detail_controller.dart';

/// Her dizi için AYRI bir controller örneği kaydeder (dizi id'si GetX tag'i
/// olarak kullanılır). Böylece A dizisinden B dizisine geçerken:
/// - B'nin kendi controller'ı boş başlar; B yüklenene kadar ekranda
///   CircularProgressIndicator görünür, A'nın verisi bir anlığına bile
///   gösterilmez.
/// - B'den geri dönüldüğünde A'nın sayfası kendi filminin verisini
///   göstermeye devam eder (B'nin verisiyle karışmaz).
class TvSeriesDetailBindings extends Bindings {
  @override
  void dependencies() {
    final seriesId = int.tryParse(Get.parameters['seriesId'] ?? '') ?? 0;
    final tag = TvSeriesDetailController.tagFor(seriesId);

    if (!Get.isRegistered<TvSeriesDetailController>(tag: tag)) {
      Get.lazyPut<TvSeriesDetailController>(
        () => TvSeriesDetailController(Get.find()),
        tag: tag,
      );
    }
  }
}
