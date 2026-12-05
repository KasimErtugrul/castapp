// lib/data/datasource/remote/movie_analysis_service.dart
// Supabase Edge Function "analyze-movie" ile konuşur. Gemini API anahtarı
// uygulamada DEĞİL, Supabase tarafında secret olarak durur.
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../models/movie_analysis_result.dart';
import '../../models/movie_detail_model.dart';

class MovieAnalysisService {
  MovieAnalysisService([SupabaseClient? client])
    : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  /// İlk analiz Gemini'de birkaç on saniye sürebilir; sonraki istekler
  /// veri tabanı önbelleğinden anında döner.
  static const Duration _timeout = Duration(seconds: 90);

  Future<MovieAnalysisResult> analyzeMovie(MovieDetailModel movie) async {
    final id = movie.id;
    if (id == null || id <= 0) {
      throw const MovieAnalysisException('Film kimliği bulunamadı.');
    }

    final directors = (movie.credits?.crew ?? const <Cast>[])
        .where((c) => c.job?.toLowerCase() == 'director')
        .map((c) => c.name)
        .whereType<String>()
        .take(2)
        .toList();

    final cast = (movie.credits?.cast ?? const <Cast>[])
        .take(6)
        .map((c) {
          final name = (c.name ?? '').trim();
          final character = (c.character ?? '').trim();
          if (name.isEmpty) return '';
          return character.isNotEmpty ? '$name ($character)' : name;
        })
        .where((item) => item.isNotEmpty)
        .toList();

    final genres = (movie.genres ?? const <Genre>[])
        .map((g) => g.name)
        .whereType<String>()
        .toList();

    final keywords = (movie.keywords?.keywords ?? const <Genre>[])
        .map((k) => k.name)
        .whereType<String>()
        .take(10)
        .toList();

    try {
      final response = await _client.functions
          .invoke(
            'analyze-movie',
            body: <String, dynamic>{
              'tmdb_id': id,
              'media_type': 'movie',
              'title': movie.title,
              'original_title': movie.originalTitle,
              'release_year': movie.releaseDate?.year,
              'runtime': movie.runtime,
              'tagline': movie.tagline,
              'overview': movie.overview,
              'genres': genres,
              'directors': directors,
              'cast': cast,
              'keywords': keywords,
            },
          )
          .timeout(_timeout);

      final data = response.data;
      if (data is! Map) {
        throw const MovieAnalysisException(
          'Analiz alınamadı. Lütfen tekrar deneyin.',
        );
      }

      final result = MovieAnalysisResult.fromJson(
        Map<String, dynamic>.from(data),
      );
      if (result.analysis.isEmpty) {
        throw const MovieAnalysisException(
          'Analiz boş döndü. Lütfen tekrar deneyin.',
        );
      }
      return result;
    } on MovieAnalysisException {
      rethrow;
    } on FunctionException catch (e) {
      // supabase_flutter 2xx dışındaki yanıtlarda FunctionException fırlatır.
      debugPrint('[MovieAnalysis] FunctionException ${e.status}: ${e.details}');
      if (e.status == 429) {
        throw const MovieAnalysisException(
          'Şu an analiz kotası yoğun, lütfen kısa süre sonra tekrar dene.',
          isQuota: true,
        );
      }
      throw const MovieAnalysisException(
        'Analiz şu an oluşturulamadı. Lütfen tekrar deneyin.',
      );
    } on TimeoutException {
      throw const MovieAnalysisException(
        'Analiz beklenenden uzun sürdü. Lütfen tekrar deneyin.',
      );
    } catch (e) {
      debugPrint('[MovieAnalysis] $e');
      throw const MovieAnalysisException(
        'İnternet bağlantınızı kontrol edip tekrar deneyin.',
      );
    }
  }
}
