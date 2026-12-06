import '../../domain/repository/person_list_repository.dart';
import '../datasource/remote/remote_datasource.dart';
import '../models/common_title_model.dart';
import '../models/genre_movies_model.dart';
import '../models/movie_collection_detail_model.dart';
import '../models/movie_detail_all_lang_videos_model.dart';
import '../models/movie_detail_model.dart';
import '../models/multi_search_model.dart';
import '../models/person_detail_model.dart';
import '../models/person_list_model.dart';
import '../models/person_search_model.dart';
import '../models/trending_person_model.dart';
import '../models/tv_episode_detail_model.dart';
import '../models/tv_season_detail_model.dart';
import '../models/tv_series_detail_model.dart';

class PersonListRepositoryImpl implements PersonListRepository {
  final RemoteDatasource remoteDatasource;

  PersonListRepositoryImpl({required this.remoteDatasource});

  @override
  Future<List<PersonListModel>> getPersonList(
    PersonLocalization localization,
    int page,
    int pageSize, {
    int seedNonce = 0,
  }) async {
    try {
      return await remoteDatasource.getPersonList(
        localization,
        page,
        pageSize,
        seedNonce: seedNonce,
      );
    } catch (e) {
      throw Exception('Failed to fetch person list: $e');
    }
  }

  @override
  Future<void> markPeopleSeen(List<int> personIds) async {
    try {
      await remoteDatasource.markPeopleSeen(personIds);
    } catch (e) {
      throw Exception('Failed to mark people as seen: $e');
    }
  }

  @override
  Future<PersonDetailModel> getPersonDetails(int personId) async {
    try {
      return await remoteDatasource.getPersonDetails(personId);
    } catch (e) {
      throw Exception('Failed to fetch person details: $e');
    }
  }

  @override
  Future<List<CommonTitleModel>> findCommonTitles(
    List<int> personIds, {
    int limit = 50,
  }) async {
    try {
      return await remoteDatasource.findCommonTitles(personIds, limit: limit);
    } catch (e) {
      throw Exception('Failed to find common titles: $e');
    }
  }

  @override
  Future<List<PersonSearchModel>> searchPeople(
    String query, {
    int limit = 10,
  }) async {
    try {
      return await remoteDatasource.searchPeople(query, limit: limit);
    } catch (e) {
      throw Exception('Failed to search people: $e');
    }
  }

  @override
  Future<MovieDetailModel> getMovieDetails(int movieId) async {
    try {
      return await remoteDatasource.getMovieDetails(movieId);
    } catch (e) {
      throw Exception('Failed to fetch movie details: $e');
    }
  }

  @override
  Future<TvSeriesDetailModel> getTvSeriesDetails(int seriesId) async {
    try {
      return await remoteDatasource.getTvSeriesDetails(seriesId);
    } catch (e) {
      throw Exception('Failed to fetch tv series details: $e');
    }
  }

  @override
  Future<TvSeasonDetailModel> getTvSeasonDetails(
    int seriesId,
    int seasonNumber,
  ) async {
    try {
      return await remoteDatasource.getTvSeasonDetails(seriesId, seasonNumber);
    } catch (e) {
      throw Exception('Failed to fetch tv season details: $e');
    }
  }

  @override
  Future<TvEpisodeDetailModel> getTvEpisodeDetails(
    int seriesId,
    int seasonNumber,
    int episodeNumber,
  ) async {
    try {
      return await remoteDatasource.getTvEpisodeDetails(
        seriesId,
        seasonNumber,
        episodeNumber,
      );
    } catch (e) {
      throw Exception('Failed to fetch tv episode details: $e');
    }
  }

  @override
  Future<MovieDetailVideosAllLangVideosModel> getMovieDetailsAllLangVideos(
    int movieId, {
    String? originalLanguage,
  }) async {
    try {
      return await remoteDatasource.getMovieDetailsAllLangVideos(
        movieId,
        originalLanguage: originalLanguage,
      );
    } catch (e) {
      throw Exception('Failed to fetch all lang movie videos: $e');
    }
  }

  @override
  Future<MovieCollectionDetailModel> getMovieCollectionDetails(
    int collectionId,
  ) async {
    try {
      return await remoteDatasource.getMovieCollectionDetails(collectionId);
    } catch (e) {
      throw Exception('Failed to fetch movie collection details: $e');
    }
  }

  @override
  Future<GenreMoviesModel> getMoviesByGenre(int genreId, int page) async {
    try {
      return await remoteDatasource.getMoviesByGenre(genreId, page);
    } catch (e) {
      throw Exception('Failed to fetch genre movies: $e');
    }
  }

  @override
  Future<GenreMoviesModel> getUpcomingTurkishMovies(int page) async {
    try {
      return await remoteDatasource.getUpcomingTurkishMovies(page);
    } catch (e) {
      throw Exception('Failed to fetch upcoming turkish movies: $e');
    }
  }

  @override
  Future<TrendingPersonModel> getTrendingPersons(
    String timeWindow,
    int page,
  ) async {
    try {
      return await remoteDatasource.getTrendingPersons(timeWindow, page);
    } catch (e) {
      throw Exception('Failed to fetch trending persons: $e');
    }
  }

  @override
  Future<MultiSearchModel> searchMulti(
    String query,
    int page, {
    bool includeAdult = false,
  }) async {
    try {
      return await remoteDatasource.searchMulti(
        query,
        page,
        includeAdult: includeAdult,
      );
    } catch (e) {
      throw Exception('Failed to fetch multi search: $e');
    }
  }
}
