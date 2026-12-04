import 'package:get/get.dart';

import '../../presentations/controllers/movie_detail_controller.dart';

class MovieDetailBindings extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<MovieDetailController>(() => MovieDetailController(Get.find()));
  }
}
