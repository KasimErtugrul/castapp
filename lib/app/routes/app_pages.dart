import 'package:get/get.dart';

import '../../presentations/controllers/common_titles_controller.dart';
import '../../presentations/controllers/genre_movies_controller.dart';
import '../../presentations/controllers/movie_collection_controller.dart';
import '../../presentations/controllers/multi_search_controller.dart';
import '../../presentations/controllers/person_events_controller.dart';
import '../../presentations/ui/common_titles/common_titles_page.dart';
import '../../presentations/ui/genre_movies/genre_movies_page.dart';
import '../../presentations/ui/movie_analysis/movie_analysis_page.dart';
import '../../presentations/ui/movie_collection/movie_collection_page.dart';
import '../../presentations/ui/movie_detail/movie_detail_page.dart';
import '../../presentations/ui/person_detail/person_detail_page.dart';
import '../../presentations/ui/person_events/person_events_page.dart';
import '../../presentations/ui/root/root_shell.dart';
import '../../presentations/ui/settings/settings_page.dart';
import '../../presentations/ui/tv_episode_detail/tv_episode_detail_page.dart';
import '../../presentations/ui/tv_seasons_detail/tv_season_detail_page.dart';
import '../../presentations/ui/tv_series_detail/tv_series_detail_page.dart';
import '../../presentations/ui/trending_persons/trending_persons_page.dart';
import '../../presentations/ui/who_is_this/who_is_this_page.dart';
import '../../presentations/ui/video_player/video_player_page.dart';
import '../bindings/movie_analysis_bindings.dart';
import '../bindings/movie_detail_bindings.dart';
import '../bindings/person_detail_bindings.dart';
import '../bindings/trending_persons_bindings.dart';
import '../bindings/tv_episode_detail_bindings.dart';
import '../bindings/tv_season_detail_bindings.dart';
import '../bindings/tv_series_detail_bindings.dart';
import '../bindings/who_is_this_bindings.dart';
import 'app_routes.dart';

class AppPages {
  static const String initial = AppRoutes.home;

  static final routes = [
    GetPage(
      name: AppRoutes.home,
      page: () => const RootShellPage(),
      binding: BindingsBuilder(() {
        if (!Get.isRegistered<MultiSearchController>()) {
          Get.lazyPut<MultiSearchController>(
            () => MultiSearchController(repository: Get.find()),
            fenix: true,
          );
        }
      }),
    ),
    GetPage(name: AppRoutes.settings, page: () => const SettingsPage()),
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
      name: AppRoutes.movieAnalysis,
      page: () => MovieAnalysisPage(
        movieId: int.tryParse(Get.parameters['movieId'] ?? '') ?? 0,
      ),
      binding: MovieAnalysisBindings(),
    ),
    GetPage(
      name: AppRoutes.tvSeriesDetail,
      page: () => TvSeriesDetailPage(
        seriesId: int.tryParse(Get.parameters['seriesId'] ?? '') ?? 0,
      ),
      binding: TvSeriesDetailBindings(),
    ),
    GetPage(
      name: AppRoutes.tvSeasonDetail,
      page: () => TvSeasonDetailPage(
        seriesId: int.tryParse(Get.parameters['seriesId'] ?? '') ?? 0,
        seasonNumber: int.tryParse(Get.parameters['seasonNumber'] ?? '') ?? 0,
      ),
      binding: TvSeasonDetailBindings(),
    ),
    GetPage(
      name: AppRoutes.tvEpisodeDetail,
      page: () => TvEpisodeDetailPage(
        seriesId: int.tryParse(Get.parameters['seriesId'] ?? '') ?? 0,
        seasonNumber: int.tryParse(Get.parameters['seasonNumber'] ?? '') ?? 0,
        episodeNumber: int.tryParse(Get.parameters['episodeNumber'] ?? '') ?? 0,
      ),
      binding: TvEpisodeDetailBindings(),
    ),
    GetPage(
      name: AppRoutes.movieCollection,
      page: () => MovieCollectionPage(
        collectionId: int.tryParse(Get.parameters['collectionId'] ?? '') ?? 0,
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
    GetPage(name: AppRoutes.videoPlayer, page: () => const VideoPlayerPage()),
    GetPage(
      name: AppRoutes.whoIsThis,
      page: () => const WhoIsThisPage(),
      binding: WhoIsThisBindings(),
    ),
    GetPage(
      name: AppRoutes.trendingPersons,
      page: () => TrendingPersonsPage(
        timeWindow: Get.parameters['timeWindow'] == 'week'
            ? 'week'
            : 'day',
      ),
      binding: TrendingPersonsBindings(),
    ),
    GetPage(
      name: AppRoutes.personEvents,
      page: () => const PersonEventsPage(),
      binding: BindingsBuilder(() {
        if (!Get.isRegistered<PersonEventsController>()) {
          Get.lazyPut<PersonEventsController>(() => PersonEventsController());
        }
      }),
    ),
  ];
}
