import 'package:get/get.dart';

import '../../domain/repository/person_list_repository.dart';
import '../../presentations/controllers/common_titles_controller.dart';
import '../../presentations/controllers/person_search_controller.dart';

class CommonTitlesBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<PersonSearchController>(
      () => PersonSearchController(repository: Get.find<PersonListRepository>()),
    );
    Get.lazyPut<CommonTitlesController>(
      () => CommonTitlesController(repository: Get.find<PersonListRepository>()),
    );
  }
}