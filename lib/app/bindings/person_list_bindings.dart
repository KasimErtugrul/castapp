import 'package:get/get.dart';

import '../../data/datasource/remote/remote_datasource.dart';
import '../../data/repository/person_list_repository_impl.dart';
import '../../domain/repository/person_list_repository.dart';
import '../../presentations/controllers/person_list_controller.dart';
import '../../presentations/controllers/trending_persons_controller.dart';
import '../../presentations/controllers/upcoming_movies_controller.dart';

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

    // Ana sayfa "Gelecek Filmler" bölümü (yerli tab): ilk erişimde tek
    // kez TMDB discover isteği atar.
    Get.lazyPut<UpcomingMoviesController>(
      () =>
          UpcomingMoviesController( Get.find<PersonListRepository>()),
    );

    // Ana sayfa "Trend Oyuncular" bölümü (yabancı tab): günlük/haftalık
    // pencereyle tek kez TMDB trending/person isteği atar.
    Get.lazyPut<TrendingPersonsController>(
      () =>
          TrendingPersonsController( Get.find<PersonListRepository>()),
    );
  }
}
