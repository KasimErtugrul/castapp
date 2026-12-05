// lib/data/models/trending_person_model.dart
// TMDB /trending/person/{time_window} tek sayfa cevabı.
// time_window: "day" (günlük) veya "week" (haftalık).
// Sonuç öğeleri trend kişi + o kişinin "known_for" (tanınan) yapıtlarını
// içerir; kartlarda profil, ad ve tanınan işlerden faydalanılır.

class TrendingPersonModel {
  const TrendingPersonModel({
    required this.page,
    required this.results,
    required this.totalPages,
    required this.totalResults,
  });

  final int page;
  final List<TrendingPerson> results;

  /// TMDB trending en fazla ~1000 sayfa döndürebilir; sonsuz kaydırma için
  /// güvenli sınır olarak 500'e kırpılır.
  final int totalPages;
  final int totalResults;

  factory TrendingPersonModel.fromJson(Map<String, dynamic> json) {
    return TrendingPersonModel(
      page: (json['page'] as num?)?.toInt() ?? 1,
      results: ((json['results'] as List?) ?? const [])
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          // id olmadan kişi detayına gidilemez; bozuk satırları atla.
          .where((item) => item['id'] is num)
          .map((item) => TrendingPerson.fromJson(item))
          .toList(),
      totalPages:
          ((json['total_pages'] as num?)?.toInt() ?? 1).clamp(0, 500),
      totalResults: (json['total_results'] as num?)?.toInt() ?? 0,
    );
  }
}

class TrendingPerson {
  const TrendingPerson({
    required this.id,
    required this.name,
    this.originalName,
    this.mediaType,
    this.popularity = 0,
    this.gender = 0,
    this.knownForDepartment,
    this.profilePath,
    this.knownFor = const [],
  });

  final int id;
  final String name;
  final String? originalName;

  /// TMDB trending cevaplarında "person" döner.
  final String? mediaType;
  final double popularity;

  /// 0 = belirtilmemiş, 1 = kadın, 2 = erkek.
  final int gender;
  final String? knownForDepartment;
  final String? profilePath;
  final List<TrendingKnownFor> knownFor;

  factory TrendingPerson.fromJson(Map<String, dynamic> json) {
    return TrendingPerson(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: (json['name'] as String?) ?? '',
      originalName: json['original_name'] as String?,
      mediaType: json['media_type'] as String?,
      popularity: (json['popularity'] as num?)?.toDouble() ?? 0,
      gender: (json['gender'] as num?)?.toInt() ?? 0,
      knownForDepartment: json['known_for_department'] as String?,
      profilePath: json['profile_path'] as String?,
      knownFor: ((json['known_for'] as List?) ?? const [])
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .where((item) => item['id'] is num)
          .map((item) => TrendingKnownFor.fromJson(item))
          .toList(),
    );
  }
}

class TrendingKnownFor {
  const TrendingKnownFor({
    required this.id,
    required this.title,
    this.originalTitle,
    this.mediaType,
    this.posterPath,
    this.backdropPath,
    this.overview,
    this.releaseDate,
    this.voteAverage = 0,
    this.voteCount = 0,
    this.genreIds = const [],
  });

  final int id;
  final String title;
  final String? originalTitle;

  /// "movie" veya "tv" dönebilir.
  final String? mediaType;
  final String? posterPath;
  final String? backdropPath;
  final String? overview;
  final DateTime? releaseDate;
  final double voteAverage;
  final int voteCount;
  final List<int> genreIds;

  factory TrendingKnownFor.fromJson(Map<String, dynamic> json) {
    return TrendingKnownFor(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: (json['title'] as String?) ?? '',
      originalTitle: json['original_title'] as String?,
      mediaType: json['media_type'] as String?,
      posterPath: json['poster_path'] as String?,
      backdropPath: json['backdrop_path'] as String?,
      overview: json['overview'] as String?,
      releaseDate: DateTime.tryParse(json['release_date']?.toString() ?? ''),
      voteAverage: (json['vote_average'] as num?)?.toDouble() ?? 0,
      voteCount: (json['vote_count'] as num?)?.toInt() ?? 0,
      genreIds: ((json['genre_ids'] as List?) ?? const [])
          .whereType<num>()
          .map((e) => e.toInt())
          .toList(),
    );
  }
}
