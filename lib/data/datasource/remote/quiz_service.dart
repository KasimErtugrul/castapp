// lib/data/datasource/remote/quiz_service.dart
// "Kim Bu?" oyunu için Supabase RPC katmanı:
//   - quiz_get_round(p_level, p_viewer, p_count, p_daily)
//   - quiz_record_answer(p_viewer, p_person_id, p_level, p_correct, p_hints, p_daily)
// Tablolara doğrudan erişim yok (RLS kapalı kapı); her şey SECURITY DEFINER
// fonksiyonlardan geçer. Cihaz kimliği ViewerIdService'ten gelir.
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../models/quiz_models.dart';
import '../local/viewer_id_service.dart';

class QuizException implements Exception {
  const QuizException(this.message);

  final String message;

  @override
  String toString() => 'QuizException: $message';
}

class QuizService {
  QuizService({SupabaseClient? client, ViewerIdService? viewerIdService})
    : _client = client ?? Supabase.instance.client,
      _viewerIdService = viewerIdService ?? ViewerIdService();

  final SupabaseClient _client;
  final ViewerIdService _viewerIdService;

  static const Duration _timeout = Duration(seconds: 20);

  /// [daily] true ise bugünün tarihiyle çağrılır: sunucu herkese aynı
  /// soruları verir. Serbest turda her çağrı farklı (ve son 14 günde
  /// cevaplanmamış öncelikli) sorular getirir.
  Future<QuizRound> fetchRound({
    required QuizLevel level,
    int count = 10,
    bool daily = false,
  }) async {
    try {
      final viewerId = await _viewerIdService.getViewerId();

      final response = await _client
          .rpc(
            'quiz_get_round',
            params: <String, dynamic>{
              'p_level': level.value,
              'p_viewer': viewerId,
              'p_count': count,
              if (daily) 'p_daily': _dateOnly(DateTime.now()),
            },
          )
          .timeout(_timeout);

      if (response is! Map) {
        throw const QuizException('Sorular alınamadı. Lütfen tekrar deneyin.');
      }

      return QuizRound.fromJson(Map<String, dynamic>.from(response));
    } on QuizException {
      rethrow;
    } on TimeoutException {
      throw const QuizException(
        'Sorular beklenenden geç geldi. Lütfen tekrar deneyin.',
      );
    } on PostgrestException catch (e) {
      debugPrint('[Quiz] PostgrestException ${e.code}: ${e.message}');
      throw const QuizException(
        'Sorular şu an hazırlanamadı. Lütfen tekrar deneyin.',
      );
    } catch (e) {
      debugPrint('[Quiz] fetchRound: $e');
      throw const QuizException(
        'İnternet bağlantınızı kontrol edip tekrar deneyin.',
      );
    }
  }

  /// Cevabı kaydeder (sunucu: günde cihaz başına en fazla 500 kayıt).
  /// Oyun akışını asla bloklamaz ve hata fırlatmaz: kayıt başarısız olursa
  /// yalnızca log düşer.
  Future<void> recordAnswer({
    required int personId,
    required QuizLevel level,
    required bool correct,
    required int hints,
    required bool daily,
  }) async {
    try {
      final viewerId = await _viewerIdService.getViewerId();
      await _client.rpc(
        'quiz_record_answer',
        params: <String, dynamic>{
          'p_viewer': viewerId,
          'p_person_id': personId,
          'p_level': level.value,
          'p_correct': correct,
          'p_hints': hints,
          'p_daily': daily,
        },
      ).timeout(_timeout);
    } catch (e) {
      debugPrint('[Quiz] recordAnswer: $e');
    }
  }

  static String _dateOnly(DateTime d) {
    final mm = d.month.toString().padLeft(2, '0');
    final dd = d.day.toString().padLeft(2, '0');
    return '${d.year}-$mm-$dd';
  }
}
