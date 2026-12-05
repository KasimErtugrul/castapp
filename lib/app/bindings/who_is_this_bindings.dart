import 'package:get/get.dart';

import '../../data/datasource/remote/quiz_service.dart';
import '../../presentations/controllers/who_is_this_controller.dart';

/// "Kim Bu?" oyunu: sayfa kapanınca controller da silinir; her açılışta
/// temiz bir oyun durumu ile başlanır (en iyi skorlar SharedPreferences'tan
/// yeniden okunur).
class WhoIsThisBindings extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<WhoIsThisController>()) {
      Get.lazyPut<WhoIsThisController>(
        () => WhoIsThisController(service: QuizService()),
      );
    }
  }
}
