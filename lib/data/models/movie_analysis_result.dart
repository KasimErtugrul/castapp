// lib/data/models/movie_analysis_result.dart
// Supabase Edge Function ("analyze-movie") yanıtı: yapay zekâ film analizi.

class MovieAnalysisResult {
  const MovieAnalysisResult({
    required this.tmdbId,
    required this.analysis,
    required this.cached,
    required this.modelUsed,
    this.title,
  });

  final int tmdbId;
  final String? title;

  /// Markdown biçiminde analiz metni (### başlıklar + paragraflar).
  final String analysis;

  /// true: veri tabanındaki hazır analiz getirildi (Gemini'ye gidilmedi).
  final bool cached;
  final String modelUsed;

  factory MovieAnalysisResult.fromJson(Map<String, dynamic> json) {
    return MovieAnalysisResult(
      tmdbId: (json['tmdb_id'] as num?)?.toInt() ?? 0,
      title: json['title'] as String?,
      analysis: (json['analysis'] as String? ?? '').trim(),
      cached: json['cached'] as bool? ?? false,
      modelUsed: json['model_used'] as String? ?? '',
    );
  }
}

/// Analiz isteği başarısız olduğunda kullanıcıya gösterilebilecek hata.
class MovieAnalysisException implements Exception {
  const MovieAnalysisException(this.message, {this.isQuota = false});

  /// Kullanıcıya gösterilecek, teknik detay içermeyen mesaj.
  final String message;

  /// Gemini kotası / hız sınırı doldu (HTTP 429).
  final bool isQuota;

  @override
  String toString() => message;
}
