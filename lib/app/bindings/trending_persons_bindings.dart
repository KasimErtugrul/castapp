// lib/app/bindings/trending_persons_bindings.dart
// "Tümünü Gör" trend kişiler sayfası binding'i. Zaman penceresi rota
// parametresinden okunur ve pencere başına tag'li controller kaydedilir;
// sayfa kendi tag'iyle controller'a erişir.
import 'package:get/get.dart';

import '../../data/datasource/remote/remote_datasource.dart';
import '../../data/repository/person_list_repository_impl.dart';
import '../../domain/repository/person_list_repository.dart';
import '../../presentations/controllers/trending_persons_list_controller.dart';

class TrendingPersonsBindings extends Bindings {
  @override
  void dependencies() {
    // Sayfa ana sayfadan bağımsız da açılabilir (deep link); repo yoksa
    // datasource zinciriyle birlikte burada da kaydedilir.
    if (!Get.isRegistered<RemoteDatasource>()) {
      Get.lazyPut<RemoteDatasource>(() => RemoteDatasourceImpl());
    }
    if (!Get.isRegistered<PersonListRepository>()) {
      Get.lazyPut<PersonListRepository>(
        () => PersonListRepositoryImpl(
          remoteDatasource: Get.find<RemoteDatasource>(),
        ),
      );
    }

    final timeWindow = Get.parameters['timeWindow'] == 'week'
        ? 'week'
        : 'day';

    Get.lazyPut<TrendingPersonsListController>(
      () => TrendingPersonsListController(
        repository: Get.find<PersonListRepository>(),
        timeWindow: timeWindow,
      ),
      tag: TrendingPersonsListController.tagFor(timeWindow),
    );
  }
}
