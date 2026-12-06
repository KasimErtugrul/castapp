import '../../data/datasource/remote/remote_datasource.dart';
import '../../data/models/common_title_model.dart';
import '../../data/models/genre_movies_model.dart';
import '../../data/models/movie_collection_detail_model.dart';
import '../../data/models/movie_detail_all_lang_videos_model.dart';
import '../../data/models/movie_detail_model.dart';
import '../../data/models/multi_search_model.dart';
import '../../data/models/person_detail_model.dart';
import '../../data/models/person_list_model.dart';
import '../../data/models/person_search_model.dart';
import '../../data/models/trending_person_model.dart';
import '../../data/models/tv_episode_detail_model.dart';
import '../../data/models/tv_season_detail_model.dart';
import '../../data/models/tv_series_detail_model.dart';

abstract class PersonListRepository {
  Future<List<PersonListModel>> getPersonList(
    PersonLocalization localization,
    int page,
    int pageSize, {
    int seedNonce = 0,
  });

  Future<void> markPeopleSeen(List<int> personIds);

  Future<PersonDetailModel> getPersonDetails(int personId);

  Future<MovieDetailModel> getMovieDetails(int movieId);

  /// TV dizisi detayı + append_to_response ile ek veriler.
  Future<TvSeriesDetailModel> getTvSeriesDetails(int seriesId);

  /// TV sezonu detayı + append_to_response ile ek veriler.
  Future<TvSeasonDetailModel> getTvSeasonDetails(
    int seriesId,
    int seasonNumber,
  );

  /// TV bölümü detayı + append_to_response ile ek veriler.
  Future<TvEpisodeDetailModel> getTvEpisodeDetails(
    int seriesId,
    int seasonNumber,
    int episodeNumber,
  );

  /// Filmin tüm dillerdeki videoları (orijinal dil + tr + en + dilsiz).
  Future<MovieDetailVideosAllLangVideosModel> getMovieDetailsAllLangVideos(
    int movieId, {
    String? originalLanguage,
  });

  Future<List<PersonSearchModel>> searchPeople(String query, {int limit = 10});

  /// Seçilen kişilerin hepsinin birlikte yer aldığı filmler.
  Future<List<CommonTitleModel>> findCommonTitles(
    List<int> personIds, {
    int limit = 50,
  });

  Future<MovieCollectionDetailModel> getMovieCollectionDetails(
    int collectionId,
  );

  /// Bir türün filmleri, TMDB discover ile sayfa sayfa (20'li).
  Future<GenreMoviesModel> getMoviesByGenre(int genreId, int page);

  /// "Gelecek Filmler": bugünden itibaren vizyona girecek Türk filmleri
  /// (TMDB discover, vizyon tarihi artan sıralı).
  Future<GenreMoviesModel> getUpcomingTurkishMovies(int page);

  /// Trend kişiler (TMDB trending/person, timeWindow: "day" | "week").
  Future<TrendingPersonModel> getTrendingPersons(
    String timeWindow,
    int page,
  );

  /// TMDB /search/multi: film + dizi + kişi karışık arama.
  Future<MultiSearchModel> searchMulti(
    String query,
    int page, {
    bool includeAdult = false,
  });
}
