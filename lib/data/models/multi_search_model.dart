// lib/data/models/multi_search_model.dart
// TMDB /search/multi tek sayfa cevabı. Sonuçlar karışıktır:
// media_type 'movie' | 'tv' | 'person' olabilir; kişi satırlarında
// title yerine name, poster yerine profile_path bulunur.
import 'common_title_model.dart';

class MultiSearchModel {
  const MultiSearchModel({
    required this.page,
    required this.results,
    required this.totalPages,
    required this.totalResults,
  });

  final int page;
  final List<MultiSearchResult> results;

  /// TMDB araması en fazla 500 sayfa döndürür; daha büyük değerler
  /// kırpılır (sonsuz kaydırma güvenli sınırı).
  final int totalPages;
  final int totalResults;

  factory MultiSearchModel.fromJson(Map<String, dynamic> json) {
    return MultiSearchModel(
      page: (json['page'] as num?)?.toInt() ?? 1,
      results: ((json['results'] as List?) ?? const [])
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .map(MultiSearchResult.tryParse)
          // Bozuk satırlar (id yok / media_type bilinmiyor) atlanır.
          .whereType<MultiSearchResult>()
          .toList(),
      totalPages:
          ((json['total_pages'] as num?)?.toInt() ?? 1).clamp(0, 500),
      totalResults: (json['total_results'] as num?)?.toInt() ?? 0,
    );
  }
}

class MultiSearchResult {
  const MultiSearchResult({
    required this.mediaType,
    required this.id,
    required this.title,
    this.originalTitle,
    this.overview,
    this.posterPath,
    this.backdropPath,
    this.profilePath,
    this.releaseDate,
    this.voteAverage,
    this.voteCount,
    this.popularity,
    this.genreIds = const [],
    this.knownFor = const [],
  });

  final String? mediaType; // 'movie' | 'tv' | 'person'
  final int id;

  /// film → title, dizi → name, kişi → name.
  final String title;
  final String? originalTitle;
  final String? overview;

  /// film/dizi → poster_path, kişi → profile_path (ayrıca tutulur).
  final String? posterPath;
  final String? backdropPath;
  final String? profilePath;

  /// film → release_date, dizi → first_air_date, kişi → null.
  final DateTime? releaseDate;
  final double? voteAverage;
  final int? voteCount;
  final double? popularity;
  final List<int> genreIds;

  /// kişi sonuçlarında tanınmış yapımlar (film/dizi satırları).
  final List<CommonTitleModel> knownFor;

  bool get isPerson => mediaType == 'person';
  bool get isTv => mediaType == 'tv';

  /// Kartta gösterilecek görsel: kişi → profil, değilse poster/backdrop.
  String? get displayImagePath => isPerson
      ? (profilePath ?? posterPath)
      : (posterPath ?? backdropPath);

  static MultiSearchResult? tryParse(Map<String, dynamic> json) {
    final rawId = json['id'];
    final mediaType = json['media_type'] as String?;
    if (rawId is! num) return null;
    if (mediaType != 'movie' && mediaType != 'tv' && mediaType != 'person') {
      return null;
    }

    final rawTitle =
        json['title'] ?? json['name'] ?? json['original_name'];
    final rawDate =
        json['release_date'] ?? json['first_air_date'] ?? json['birthday'];

    return MultiSearchResult(
      mediaType: mediaType,
      id: rawId.toInt(),
      title:
          (rawTitle as String?)?.trim().isNotEmpty == true
              ? rawTitle!.trim()
              : (mediaType == 'person' ? 'İsimsiz Kişi' : 'Başlıksız Yapım'),
      originalTitle:
          (json['original_title'] ?? json['original_name']) as String?,
      overview: json['overview'] as String?,
      posterPath: json['poster_path'] as String?,
      backdropPath: json['backdrop_path'] as String?,
      profilePath: json['profile_path'] as String?,
      releaseDate: rawDate == null || rawDate.toString().isEmpty
          ? null
          : DateTime.tryParse(rawDate.toString()),
      voteAverage: (json['vote_average'] as num?)?.toDouble(),
      voteCount: (json['vote_count'] as num?)?.toInt(),
      popularity: (json['popularity'] as num?)?.toDouble(),
      genreIds: ((json['genre_ids'] as List?) ?? const [])
          .whereType<num>()
          .map((e) => e.toInt())
          .toList(),
      knownFor: ((json['known_for'] as List?) ?? const [])
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .where((item) => item['id'] is num)
          .map((item) {
            final type = item['media_type'] as String? ?? 'movie';
            return CommonTitleModel.fromJson({...item, 'media_type': type});
          })
          .toList(),
    );
  }
}
