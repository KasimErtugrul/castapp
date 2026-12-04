import 'package:get/get.dart';

import '../../data/datasource/remote/remote_datasource.dart';
import '../../data/repository/person_list_repository_impl.dart';
import '../../domain/repository/person_list_repository.dart';
import '../../presentations/controllers/person_list_controller.dart';

class PersonListBindings extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<RemoteDatasource>(() => RemoteDatasourceImpl());
    Get.lazyPut<PersonListRepository>(
      () => PersonListRepositoryImpl(
        remoteDatasource: Get.find<RemoteDatasource>(),
      ),
    );

    Get.lazyPut<PersonListController>(
      () => PersonListController(repository: Get.find<PersonListRepository>()),
    );
  }
}
