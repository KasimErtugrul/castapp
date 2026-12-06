// lib/data/datasource/local/viewer_id_service.dart
import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

/// Cihaza özel, kalıcı ve rastgele bir kullanıcı kimliği üretir.
/// Supabase tarafında `p_viewer` olarak kullanılır (görülen kişileri takip için).
/// Auth yok: uygulama silinip yüklenirse yeni id üretilir, bu normaldir.
class ViewerIdService {
  ViewerIdService._();
  static final ViewerIdService _instance = ViewerIdService._();
  factory ViewerIdService() => _instance;

  static const String _prefsKey = 'viewer_id';
  String? _cached;

  Future<String> getViewerId() async {
    final cached = _cached;
    if (cached != null) return cached;

    final prefs = await SharedPreferences.getInstance();
    var id = prefs.getString(_prefsKey);

    if (id == null || id.isEmpty) {
      id = _generate();
      await prefs.setString(_prefsKey, id);
    }

    _cached = id;
    return id;
  }

  /// Ayarlar sayfasından çağrılır: mevcut kimliği siler ve yenisini
  /// üretip döner ("görülen kişiler" geçmişi yeni kimlikle başlar).
  Future<String> reset() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_prefsKey);
    _cached = null;
    return getViewerId();
  }

  // 32 karakterlik hex (sunucu limiti: 100 karakter)
  String _generate() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    return bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  }
}