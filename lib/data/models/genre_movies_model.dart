// lib/data/models/genre_movies_model.dart
// TMDB discover/movie?with_genres=... tek sayfa cevabı.
// Sonuç öğeleri mevcut CommonTitleModel ile parse edilir (film kartları
// ve film detayına geçiş için ihtiyaç duyulan tüm alanları içerir).
import 'common_title_model.dart';

class GenreMoviesModel {
  const GenreMoviesModel({
    required this.page,
    required this.results,
    required this.totalPages,
    required this.totalResults,
  });

  final int page;
  final List<CommonTitleModel> results;

  /// TMDB discover en fazla 500 sayfa döndürür; daha büyük değerler
  /// kırpılır (sonsuz kaydırma güvenli sınırı).
  final int totalPages;
  final int totalResults;

  factory GenreMoviesModel.fromJson(Map<String, dynamic> json) {
    return GenreMoviesModel(
      page: (json['page'] as num?)?.toInt() ?? 1,
      results: ((json['results'] as List?) ?? const [])
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          // id olmadan film detayına gidilemez; bozuk satırları atla.
          .where((item) => item['id'] is num)
          .map((item) => CommonTitleModel.fromJson({
                ...item,
                'media_type': 'movie',
              }))
          .toList(),
      totalPages:
          ((json['total_pages'] as num?)?.toInt() ?? 1).clamp(0, 500),
      totalResults: (json['total_results'] as num?)?.toInt() ?? 0,
    );
  }
}
