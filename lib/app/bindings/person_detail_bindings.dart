import 'package:get/get.dart';

import '../../domain/repository/person_list_repository.dart';
import '../../presentations/controllers/person_detail_controller.dart';

class PersonDetailBindings extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<PersonDetailController>(
      () =>
          PersonDetailController(repository: Get.find<PersonListRepository>()),
    );
  }
}
