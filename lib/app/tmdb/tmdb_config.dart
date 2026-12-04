import 'package:tmdb_api/tmdb_api.dart';

class TmdbConfig {
  // TODO: Bu değerleri koddan çıkarıp --dart-define ile verin ve token'ı yenileyin.
  static const String apiKey = '6446e03fe7945f3dcef085c50e4127b4';
  static const String readAccessToken =
      'eyJhbGciOiJIUzI1NiJ9.eyJhdWQiOiI2NDQ2ZTAzZmU3OTQ1ZjNkY2VmMDg1YzUwZTQxMjdiNCIsIm5iZiI6MTY5MzUxODk5NS4yMDgsInN1YiI6IjY0ZjEwYzkzY2FhNTA4MDEwYWU2Yzc4NiIsInNjb3BlcyI6WyJhcGlfcmVhZCJdLCJ2ZXJzaW9uIjoxfQ.SoBqpieLr6YuDhhVntB1J4r0yuM_QXiNc_33OLjyjhY';

  static const String baseUrl = 'https://api.themoviedb.org/3';
  static const String language = 'tr-TR';

  static final tmdbWithCustomLogs = TMDB(
    defaultLanguage: language,
    ApiKeys(apiKey, readAccessToken),
  );
}