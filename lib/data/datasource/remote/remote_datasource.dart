import 'dart:async';
import 'dart:convert';
import 'dart:developer';

import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../app/settings/settings_service.dart';
import '../../../app/tmdb/tmdb_config.dart';
import '../../models/common_title_model.dart';
import '../../models/genre_movies_model.dart';
import '../../models/movie_collection_detail_model.dart';
import '../../models/movie_detail_all_lang_videos_model.dart';
import '../../models/movie_detail_model.dart';
import '../../models/multi_search_model.dart';
import '../../models/person_detail_model.dart';
import '../../models/person_list_model.dart';
import '../../models/person_search_model.dart';
import '../../models/trending_person_model.dart';
import '../../models/tv_episode_detail_model.dart';
import '../../models/tv_season_detail_model.dart';
import '../../models/tv_series_detail_model.dart';
import '../local/viewer_id_service.dart';

enum PersonLocalization { karisik, yerli, yabanci }

abstract class RemoteDatasource {
  Future<List<PersonListModel>> getPersonList(
    PersonLocalization localization,
    int page,
    int pageSize, {
    int seedNonce = 0,
  });

  Future<void> markPeopleSeen(List<int> personIds);

  Future<PersonDetailModel> getPersonDetails(int personId);

  Future<MovieDetailModel> getMovieDetails(int movieId);

  /// TV dizisi detayı + append_to_response (aggregate_credits, credits,
  /// episode_groups, external_ids, images, keywords, videos, watch/providers).
  Future<TvSeriesDetailModel> getTvSeriesDetails(int seriesId);

  /// TV sezonu detayı + append_to_response (aggregate_credits, credits,
  /// external_ids, images, videos, watch/providers).
  Future<TvSeasonDetailModel> getTvSeasonDetails(
    int seriesId,
    int seasonNumber,
  );

  /// TV bölümü detayı + append_to_response (credits, external_ids,
  /// images, videos).
  Future<TvEpisodeDetailModel> getTvEpisodeDetails(
    int seriesId,
    int seasonNumber,
    int episodeNumber,
  );

  Future<MovieCollectionDetailModel> getMovieCollectionDetails(
    int collectionId,
  );

  /// Filmin tüm dillerdeki videoları (orijinal dil + tr + en + dilsiz).
  Future<MovieDetailVideosAllLangVideosModel> getMovieDetailsAllLangVideos(
    int movieId, {
    String? originalLanguage,
  });

  Future<List<PersonSearchModel>> searchPeople(String query, {int limit = 10});

  /// Seçilen kişilerin HEPSİNİN birlikte yer aldığı filmler
  /// (TMDB discover/movie?with_people=a,b,c → virgül = AND).
  Future<List<CommonTitleModel>> findCommonTitles(
    List<int> personIds, {
    int limit = 50,
  });

  /// Bir türün filmleri, TMDB discover/movie?with_genres ile sayfa sayfa.
  Future<GenreMoviesModel> getMoviesByGenre(int genreId, int page);

  /// "Gelecek Filmler": bugünden itibaren vizyona girecek Türk filmleri,
  /// vizyon tarihine göre artan sıralı (primary_release_date.asc).
  Future<GenreMoviesModel> getUpcomingTurkishMovies(int page);

  /// TMDB trending/person/{time_window} (time_window: "day" | "week").
  Future<TrendingPersonModel> getTrendingPersons(
    String timeWindow,
    int page,
  );

  /// TMDB /search/multi: film + dizi + kişi karışık arama, sayfa sayfa.
  Future<MultiSearchModel> searchMulti(
    String query,
    int page, {
    bool includeAdult = false,
  });
}

class RemoteDatasourceImpl extends RemoteDatasource {
  RemoteDatasourceImpl({ViewerIdService? viewerIdService})
    : _viewerIdService = viewerIdService ?? ViewerIdService();

  final ViewerIdService _viewerIdService;
  final supabase = Supabase.instance.client;
  final http.Client _http = http.Client();

  static const int _markChunkSize = 100;

  // TMDB discover sayfa başına 20 sonuç döner (sabit).
  static const int _discoverPageSize = 20;
  static const int _maxDiscoverPages = 5;
  static const Duration _requestTimeout = Duration(seconds: 15);
  static const int _maxCacheEntries = 30;

  /// Oturum boyu cache: anahtar = sıralı kişi id'leri.
  final Map<String, List<CommonTitleModel>> _commonCache = {};

  String _buildSeed(String viewerId, int seedNonce) {
    final day = DateTime.now().toUtc().toIso8601String().substring(0, 10);
    return '$viewerId-$day-$seedNonce';
  }

  @override
  Future<List<PersonListModel>> getPersonList(
    PersonLocalization localization,
    int page,
    int pageSize, {
    int seedNonce = 0,
  }) async {
    try {
      final viewerId = await _viewerIdService.getViewerId();

      final response = await supabase.rpc(
        'get_top_people',
        params: {
          'p_type': localization.name,
          'p_page': page,
          'p_page_size': pageSize,
          'p_seed': _buildSeed(viewerId, seedNonce),
          'p_viewer': viewerId,
        },
      );

      final list = (response as List<dynamic>? ?? []);

      return list
          .map(
            (item) => PersonListModel.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList();
    } catch (e, stackTrace) {
      throw Exception(
        'Failed to fetch person list: $e, Stack trace: $stackTrace',
      );
    }
  }

  @override
  Future<void> markPeopleSeen(List<int> personIds) async {
    if (personIds.isEmpty) return;

    try {
      final viewerId = await _viewerIdService.getViewerId();

      for (var i = 0; i < personIds.length; i += _markChunkSize) {
        final end = (i + _markChunkSize < personIds.length)
            ? i + _markChunkSize
            : personIds.length;

        await supabase.rpc(
          'mark_people_seen',
          params: {
            'p_viewer': viewerId,
            'p_person_ids': personIds.sublist(i, end),
          },
        );
      }
    } catch (e, stackTrace) {
      throw Exception(
        'Failed to mark people as seen: $e, Stack trace: $stackTrace',
      );
    }
  }

  @override
  Future<PersonDetailModel> getPersonDetails(int personId) async {
    try {
      var result = await TmdbConfig.tmdbWithCustomLogs.v3.people.getDetails(
        personId,
        appendToResponse: 'combined_credits,external_ids,images,latest',
      );
      return PersonDetailModel.fromJson(result as Map<String, dynamic>);
    } catch (e, stackTrace) {
      throw Exception(
        'Failed to fetch person details: $e Stack trace: $stackTrace',
      );
    }
  }

  @override
  Future<MovieDetailModel> getMovieDetails(int movieId) async {
    try {
      var result = await TmdbConfig.tmdbWithCustomLogs.v3.movies.getDetails(
        movieId,
        appendToResponse: 'credits,external_ids,images,release_dates,videos',
      );
      return MovieDetailModel.fromJson(result as Map<String, dynamic>);
    } catch (e, stackTrace) {
      throw Exception(
        'Failed to fetch movie details: $e Stack trace: $stackTrace',
      );
    }
  }

  @override
  Future<TvSeriesDetailModel> getTvSeriesDetails(int seriesId) async {
    try {
      // append_to_response ile tek istekte tüm ek veriler alınır.
      // include_image_language: tr/en/dilsiz görselleri de getirir.
      final uri = Uri.parse('${TmdbConfig.baseUrl}/tv/$seriesId').replace(
        queryParameters: {
          'language': TmdbConfig.language,
          'append_to_response':
              'aggregate_credits,credits,episode_groups,external_ids,'
                  'images,keywords,videos,watch/providers',
          'include_image_language': 'tr,en,null',
        },
      );

      final res = await _http
          .get(
            uri,
            headers: {
              'Authorization': 'Bearer ${TmdbConfig.readAccessToken}',
              'accept': 'application/json',
            },
          )
          .timeout(_requestTimeout);

      if (res.statusCode != 200) {
        throw Exception('TMDB tv details request failed: HTTP ${res.statusCode}');
      }

      return TvSeriesDetailModel.fromJson(
        Map<String, dynamic>.from(
          jsonDecode(utf8.decode(res.bodyBytes)) as Map,
        ),
      );
    } catch (e, stackTrace) {
      throw Exception(
        'Failed to fetch tv series details: $e Stack trace: $stackTrace',
      );
    }
  }

  @override
  Future<TvSeasonDetailModel> getTvSeasonDetails(
    int seriesId,
    int seasonNumber,
  ) async {
    try {
      // append_to_response ile tek istekte tüm ek veriler alınır.
      // include_image_language: tr/en/dilsiz görselleri de getirir.
      final uri = Uri.parse(
        '${TmdbConfig.baseUrl}/tv/$seriesId/season/$seasonNumber',
      ).replace(
        queryParameters: {
          'language': TmdbConfig.language,
          'append_to_response':
              'aggregate_credits,credits,external_ids,images,videos,watch/providers',
          'include_image_language': 'tr,en,null',
        },
      );

      final res = await _http
          .get(
            uri,
            headers: {
              'Authorization': 'Bearer ${TmdbConfig.readAccessToken}',
              'accept': 'application/json',
            },
          )
          .timeout(_requestTimeout);

      if (res.statusCode != 200) {
        throw Exception(
          'TMDB season details request failed: HTTP ${res.statusCode}',
        );
      }

      return TvSeasonDetailModel.fromJson(
        Map<String, dynamic>.from(
          jsonDecode(utf8.decode(res.bodyBytes)) as Map,
        ),
      );
    } catch (e, stackTrace) {
      throw Exception(
        'Failed to fetch tv season details: $e Stack trace: $stackTrace',
      );
    }
  }

  @override
  Future<TvEpisodeDetailModel> getTvEpisodeDetails(
    int seriesId,
    int seasonNumber,
    int episodeNumber,
  ) async {
    try {
      // append_to_response ile tek istekte tüm ek veriler alınır.
      // include_image_language: tr/en/dilsiz görselleri de getirir.
      final uri = Uri.parse(
        '${TmdbConfig.baseUrl}/tv/$seriesId/season/$seasonNumber/episode/$episodeNumber',
      ).replace(
        queryParameters: {
          'language': TmdbConfig.language,
          'append_to_response': 'credits,external_ids,images,videos',
          'include_image_language': 'tr,en,null',
        },
      );

      final res = await _http
          .get(
            uri,
            headers: {
              'Authorization': 'Bearer ${TmdbConfig.readAccessToken}',
              'accept': 'application/json',
            },
          )
          .timeout(_requestTimeout);

      if (res.statusCode != 200) {
        throw Exception(
          'TMDB episode details request failed: HTTP ${res.statusCode}',
        );
      }

      return TvEpisodeDetailModel.fromJson(
        Map<String, dynamic>.from(
          jsonDecode(utf8.decode(res.bodyBytes)) as Map,
        ),
      );
    } catch (e, stackTrace) {
      throw Exception(
        'Failed to fetch tv episode details: $e Stack trace: $stackTrace',
      );
    }
  }

  @override
  Future<MovieCollectionDetailModel> getMovieCollectionDetails(
    int collectionId,
  ) async {
    try {
      var result = await TmdbConfig.tmdbWithCustomLogs.v3.collections
          .getDetails(collectionId, language: TmdbConfig.language);
      return MovieCollectionDetailModel.fromJson(
        result as Map<String, dynamic>,
      );
    } catch (e, stackTrace) {
      throw Exception(
        'Failed to fetch movie collection details: $e Stack trace: $stackTrace',
      );
    }
  }

  @override
  Future<MovieDetailVideosAllLangVideosModel> getMovieDetailsAllLangVideos(
    int movieId, {
    String? originalLanguage,
  }) async {
    try {
      // TMDB davranışı: videos uç noktası language parametresiyle sadece o
      // dildeki videoları döndürür; include_video_language verildiğinde ise
      // video dilleri bu listeyle sınırlanır (language video filtresi için
      // yok sayılır, en fazla ~5 dil kodu kabul edilir). Wildcard olmadığı
      // için orijinal dil + tr + en + null (dilsiz) kombinasyonu kullanılır.
      final videoLanguages = <String>{'tr', 'en', 'null'};
      final orig = originalLanguage?.trim().toLowerCase();
      if (orig != null && orig.isNotEmpty && orig != 'tr') {
        videoLanguages.add(orig);
      }

      final uri = Uri.parse('${TmdbConfig.baseUrl}/movie/$movieId/videos')
          .replace(
            queryParameters: {
              'include_video_language': videoLanguages.join(','),
              'language': TmdbConfig.language,
            },
          );

      final res = await _http
          .get(
            uri,
            headers: {
              'Authorization': 'Bearer ${TmdbConfig.readAccessToken}',
              'accept': 'application/json',
            },
          )
          .timeout(_requestTimeout);

      if (res.statusCode != 200) {
        throw Exception('TMDB videos request failed: HTTP ${res.statusCode}');
      }

      return MovieDetailVideosAllLangVideosModel.fromJson(
        jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>,
      );
    } catch (e, stackTrace) {
      throw Exception(
        'Failed to fetch all lang movie videos: $e Stack trace: $stackTrace',
      );
    }
  }

  @override
  Future<List<PersonSearchModel>> searchPeople(
    String query, {
    int limit = 10,
  }) async {
    final q = query.trim();
    if (q.length < 2) return [];

    try {
      final response = await supabase.rpc(
        'search_people',
        params: {'p_query': q, 'p_limit': limit.clamp(1, 50)},
      );
      if (SettingsService.tryGet()?.debugLogging.value ?? false) {
        log('searchPeople response: $response');
      }
      return (response as List<dynamic>? ?? [])
          .map(
            (item) => PersonSearchModel.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList();
    } catch (e, stackTrace) {
      throw Exception('Failed to search people: $e, Stack trace: $stackTrace');
    }
  }

  /// TMDB discover/movie ortak isteği. 429'da bir kez bekleyip tekrar dener.
  Future<Map<String, dynamic>> _getDiscoverJson(
    Map<String, String> queryParameters,
    int page,
  ) async {
    final uri = Uri.parse('${TmdbConfig.baseUrl}/discover/movie').replace(
      queryParameters: queryParameters,
    );

    for (var attempt = 0; attempt < 2; attempt++) {
      final res = await _http
          .get(
            uri,
            headers: {
              'Authorization': 'Bearer ${TmdbConfig.readAccessToken}',
              'accept': 'application/json',
            },
          )
          .timeout(_requestTimeout);

      if (res.statusCode == 200) {
        return Map<String, dynamic>.from(
          jsonDecode(utf8.decode(res.bodyBytes)) as Map,
        );
      }

      if (res.statusCode == 429 && attempt == 0) {
        final retryAfter = int.tryParse(res.headers['retry-after'] ?? '') ?? 1;
        await Future<void>.delayed(Duration(seconds: retryAfter.clamp(1, 5)));
        continue;
      }

      throw Exception(
        'TMDB discover hatası: HTTP ${res.statusCode} (sayfa $page)',
      );
    }

    throw Exception('TMDB discover isteği başarısız (sayfa $page)');
  }

  /// Kişilere göre discover tek sayfa isteği.
  Future<Map<String, dynamic>> _fetchDiscoverMoviesPage(
    String withPeople,
    int page,
  ) {
    return _getDiscoverJson({
      'with_people': withPeople, // virgül = AND, pipe (|) = OR
      'language': TmdbConfig.language,
      'sort_by': 'popularity.desc',
      'include_adult': 'false',
      'include_video': 'false',
      'page': '$page',
    }, page);
  }

  @override
  Future<GenreMoviesModel> getMoviesByGenre(int genreId, int page) async {
    try {
      final data = await _getDiscoverJson({
        'with_genres': '$genreId',
        'language': TmdbConfig.language,
        'sort_by': 'popularity.desc',
        'include_adult': 'false',
        'include_video': 'false',
        'page': '$page',
      }, page);

      return GenreMoviesModel.fromJson(data);
    } catch (e, stackTrace) {
      throw Exception(
        'Failed to fetch genre movies: $e Stack trace: $stackTrace',
      );
    }
  }

  @override
  Future<GenreMoviesModel> getUpcomingTurkishMovies(int page) async {
    try {
      // release_date.gte her istekte güncel gün ile hesaplanır; böylece
      // liste her zaman "bugünden itibaren gelecek filmler" olur.
      final now = DateTime.now();
      final dateKey =
          '${now.year.toString().padLeft(4, '0')}-'
          '${now.month.toString().padLeft(2, '0')}-'
          '${now.day.toString().padLeft(2, '0')}';

      final data = await _getDiscoverJson({
        'include_adult': 'false',
        'include_video': 'false',
        'language': TmdbConfig.language,
        'region': 'TR',
        'release_date.gte': dateKey,
        'sort_by': 'primary_release_date.asc',
        'with_origin_country': 'TR',
        'with_original_language': 'tr',
        // 2|3 = sinema vizyonu (theatrical) release tipleri.
        'with_release_type': '2|3',
        'page': '$page',
      }, page);

      return GenreMoviesModel.fromJson(data);
    } catch (e, stackTrace) {
      throw Exception(
        'Failed to fetch upcoming turkish movies: $e Stack trace: $stackTrace',
      );
    }
  }

  @override
  Future<TrendingPersonModel> getTrendingPersons(
    String timeWindow,
    int page,
  ) async {
    try {
      // Yalnızca geçerli zaman pencereleri kabul edilir.
      final window = timeWindow == 'week' ? 'week' : 'day';
      final uri = Uri.parse('${TmdbConfig.baseUrl}/trending/person/$window')
          .replace(
            queryParameters: {
              'language': TmdbConfig.language,
              'page': '$page',
            },
          );

      final res = await _http
          .get(
            uri,
            headers: {
              'Authorization': 'Bearer ${TmdbConfig.readAccessToken}',
              'accept': 'application/json',
            },
          )
          .timeout(_requestTimeout);

      if (res.statusCode != 200) {
        throw Exception(
          'TMDB trending persons request failed: HTTP ${res.statusCode}',
        );
      }

      return TrendingPersonModel.fromJson(
        Map<String, dynamic>.from(
          jsonDecode(utf8.decode(res.bodyBytes)) as Map,
        ),
      );
    } catch (e, stackTrace) {
      throw Exception(
        'Failed to fetch trending persons: $e Stack trace: $stackTrace',
      );
    }
  }

  @override
  Future<MultiSearchModel> searchMulti(
    String query,
    int page, {
    bool includeAdult = false,
  }) async {
    try {
      final trimmed = query.trim();
      if (trimmed.isEmpty) {
        return const MultiSearchModel(
          page: 1,
          results: [],
          totalPages: 0,
          totalResults: 0,
        );
      }

      final uri = Uri.parse('${TmdbConfig.baseUrl}/search/multi')
          .replace(
            queryParameters: {
              'query': trimmed,
              'include_adult': includeAdult ? 'true' : 'false',
              'language': TmdbConfig.language,
              'page': '$page',
            },
          );

      final res = await _http
          .get(
            uri,
            headers: {
              'Authorization': 'Bearer ${TmdbConfig.readAccessToken}',
              'accept': 'application/json',
            },
          )
          .timeout(_requestTimeout);

      if (res.statusCode != 200) {
        throw Exception(
          'TMDB multi search request failed: HTTP ${res.statusCode}',
        );
      }

      return MultiSearchModel.fromJson(
        Map<String, dynamic>.from(
          jsonDecode(utf8.decode(res.bodyBytes)) as Map,
        ),
      );
    } catch (e, stackTrace) {
      throw Exception(
        'Failed to fetch multi search: $e Stack trace: $stackTrace',
      );
    }
  }

  @override
  Future<List<CommonTitleModel>> findCommonTitles(
    List<int> personIds, {
    int limit = 50,
  }) async {
    final ids = personIds.toSet().toList()..sort();
    if (ids.length < 2 || ids.length > 10) {
      throw ArgumentError('2 ile 10 arasında farklı kişi seçilmeli.');
    }

    final safeLimit = limit.clamp(1, 200);
    final cacheKey = ids.join(',');

    final cached = _commonCache[cacheKey];
    if (cached != null && cached.length >= safeLimit) {
      return cached.take(safeLimit).toList();
    }

    try {
      final withPeople = cacheKey; // "74376,77349,109445"

      final neededPages =
          ((safeLimit + _discoverPageSize - 1) ~/ _discoverPageSize).clamp(
            1,
            _maxDiscoverPages,
          );

      final first = await _fetchDiscoverMoviesPage(withPeople, 1);
      final totalPages = (first['total_pages'] as num?)?.toInt() ?? 1;
      final lastPage = totalPages < neededPages ? totalPages : neededPages;

      final rawResults = <Map<String, dynamic>>[
        ..._extractResults(first['results']),
      ];

      if (lastPage > 1) {
        final rest = await Future.wait([
          for (var p = 2; p <= lastPage; p++)
            _fetchDiscoverMoviesPage(withPeople, p),
        ]);
        for (final page in rest) {
          rawResults.addAll(_extractResults(page['results']));
        }
      }

      final seen = <int>{};
      final items = <CommonTitleModel>[];
      for (final raw in rawResults) {
        final rawId = raw['id'];
        if (rawId is! num) continue;
        final id = rawId.toInt();
        if (!seen.add(id)) continue;

        items.add(
          CommonTitleModel.fromJson({
            ...raw,
            'id': id,
            'title_id': id,
            'media_type': 'movie',
          }),
        );
      }

      if (_commonCache.length >= _maxCacheEntries) {
        _commonCache.remove(_commonCache.keys.first);
      }
      _commonCache[cacheKey] = items;

      if (SettingsService.tryGet()?.debugLogging.value ?? false) {
        log('findCommonTitles response: ${items.length} movies');
      }
      return items.take(safeLimit).toList();
    } catch (e, stackTrace) {
      throw Exception(
        'Failed to find common titles: $e, Stack trace: $stackTrace',
      );
    }
  }

  List<Map<String, dynamic>> _extractResults(dynamic rawList) {
    if (rawList is! List) return const [];
    return rawList
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }
}
