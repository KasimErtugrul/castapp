// lib/data/datasource/remote/person_events_service.dart
// Ana sayfa appbar'ındaki "Doğum Günleri & Yıl Dönümleri" ekranı için
// Supabase view katmanı: person_month_events (security_invoker view).
// View; bu ay içinde doğum günü ve ölüm yıldönümü olan kişileri döner.
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../models/person_month_event_model.dart';

class PersonEventsException implements Exception {
  const PersonEventsException(this.message);

  final String message;

  @override
  String toString() => 'PersonEventsException: $message';
}

class PersonEventsService {
  PersonEventsService({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  static const Duration _timeout = Duration(seconds: 20);

  /// Bu ayın doğum günü + ölüm yıldönümü olaylarını getirir.
  /// Sıralamayı (gün -> popülerlik) istemci tarafında yaparız; view'ın
  /// popularity alanının tipi (numeric/string) PostgREST sıralamasında
  /// sorun çıkarsa diye veriye dokunmadan güvenli yol budur.
  Future<List<PersonMonthEventModel>> fetchMonthEvents() async {
    try {
      final response = await _client
          .from('person_month_events')
          .select()
          .timeout(_timeout);

      final list = (response as List<dynamic>? ?? const <dynamic>[]);

      return list
          .whereType<Map<String, dynamic>>()
          .map(PersonMonthEventModel.fromJson)
          .toList();
    } on PersonEventsException {
      rethrow;
    } catch (e) {
      throw PersonEventsException(
        'Bu ayın olayları yüklenemedi. Bağlantını kontrol edip tekrar dene.',
      );
    }
  }
}
