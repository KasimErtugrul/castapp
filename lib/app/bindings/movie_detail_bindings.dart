import 'package:get/get.dart';

import '../../presentations/controllers/movie_detail_controller.dart';

/// Her film için AYRI bir controller örneği kaydeder (film id'si GetX tag'i
/// olarak kullanılır). Böylece A filminden B filmine geçerken:
/// - B'nin kendi controller'ı boş başlar; B yüklenene kadar ekranda
///   CircularProgressIndicator görünür, A'nın verisi bir anlığına bile
///   gösterilmez.
/// - B'den geri dönüldüğünde A'nın sayfası kendi filminin verisini
///   göstermeye devam eder (B'nin verisiyle karışmaz).
class MovieDetailBindings extends Bindings {
  @override
  void dependencies() {
    final movieId = int.tryParse(Get.parameters['movieId'] ?? '') ?? 0;
    final tag = MovieDetailController.tagFor(movieId);

    if (!Get.isRegistered<MovieDetailController>(tag: tag)) {
      Get.lazyPut<MovieDetailController>(
        () => MovieDetailController(Get.find()),
        tag: tag,
      );
    }
  }
}
