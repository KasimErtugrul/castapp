import 'package:get/get.dart';

import '../../presentations/controllers/common_titles_controller.dart';
import '../../presentations/controllers/movie_collection_controller.dart';
import '../../presentations/controllers/genre_movies_controller.dart';
import '../../presentations/ui/common_titles/common_titles_page.dart';
import '../../presentations/ui/genre_movies/genre_movies_page.dart';
import '../../presentations/ui/home/home_page.dart';
import '../../presentations/ui/movie_collection/movie_collection_page.dart';
import '../../presentations/ui/movie_detail/movie_detail_page.dart';
import '../../presentations/ui/person_detail/person_detail_page.dart';
import '../../presentations/ui/video_player/video_player_page.dart';
import '../bindings/movie_detail_bindings.dart';
import '../bindings/person_detail_bindings.dart';
import 'app_routes.dart';

class AppPages {
  static const String initial = AppRoutes.home;

  static final routes = [
    GetPage(
      name: AppRoutes.home,
      page: () => const MyHomePage(),
    ),
    GetPage(
      name: AppRoutes.personDetail,
      page: () => PersonDetailPage(
        personId: int.tryParse(Get.parameters['personId'] ?? '') ?? 0,
      ),
      binding: PersonDetailBindings(),
    ),
    GetPage(
      name: AppRoutes.commonTitles,
      page: () => const CommonTitlesPage(),
      binding: BindingsBuilder(() {
        if (!Get.isRegistered<CommonTitlesController>()) {
          Get.lazyPut<CommonTitlesController>(
            () => CommonTitlesController(repository: Get.find()),
          );
        }
      }),
    ),
    GetPage(
      name: AppRoutes.movieDetail,
      page: () => MovieDetailPage(
        movieId: int.tryParse(Get.parameters['movieId'] ?? '') ?? 0,
      ),
      binding: MovieDetailBindings(),
    ),
    GetPage(
      name: AppRoutes.movieCollection,
      page: () => MovieCollectionPage(
        collectionId:
            int.tryParse(Get.parameters['collectionId'] ?? '') ?? 0,
      ),
      binding: BindingsBuilder(() {
        if (!Get.isRegistered<MovieCollectionController>()) {
          Get.lazyPut<MovieCollectionController>(
            () => MovieCollectionController(repository: Get.find()),
          );
        }
      }),
    ),
    GetPage(
      name: AppRoutes.genreMovies,
      page: () => GenreMoviesPage(
        genreId: int.tryParse(Get.parameters['genreId'] ?? '') ?? 0,
      ),
      binding: BindingsBuilder(() {
        if (!Get.isRegistered<GenreMoviesController>()) {
          Get.lazyPut<GenreMoviesController>(
            () => GenreMoviesController(repository: Get.find()),
          );
        }
      }),
    ),
    GetPage(
      name: AppRoutes.videoPlayer,
      page: () => const VideoPlayerPage(),
    ),
  ];
}
