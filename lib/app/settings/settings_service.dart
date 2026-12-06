// lib/app/settings/settings_service.dart
// Merkezi ayar servisi: tüm kullanıcı tercihleri Rx olarak tutulur ve
// shared_preferences'a anında yazılır. main.dart'ta kalıcı olarak
// kaydedilir; sayfalar/controller'lar Get.find ile erişir.
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsService extends GetxService {
  // ---- Varsayılanlar (UI ve testlerle birebir aynı) ----
  static const int defaultPersonSearchLimit = 15;
  static const int minPersonSearchLimit = 5;
  static const int maxPersonSearchLimit = 30;
  static const int defaultSearchDebounceMs = 400;
  static const int minSearchDebounceMs = 200;
  static const int maxSearchDebounceMs = 1500;
  static const bool defaultAutoFindCommonTitles = true;
  static const bool defaultRememberEventFilter = false;
  static const String defaultSavedEventFilter = 'tumu';

  // ---- Prefs anahtarları ----
  static const String _keyPersonSearchLimit = 'settings.person_search_limit';
  static const String _keySearchDebounceMs = 'settings.search_debounce_ms';
  static const String _keyAutoFindCommonTitles =
      'settings.auto_find_common_titles';
  static const String _keyRememberEventFilter =
      'settings.remember_event_filter';
  static const String _keySavedEventFilter = 'settings.saved_event_filter';

  /// "Kim Bu?" oyununun rekor anahtar öneki (who_is_this_controller ile aynı).
  static const String quizBestPrefix = 'quiz_best_';

  // ---- Reaktif değerler ----
  final RxInt personSearchLimit = defaultPersonSearchLimit.obs;
  final RxInt searchDebounceMs = defaultSearchDebounceMs.obs;
  final RxBool autoFindCommonTitles = defaultAutoFindCommonTitles.obs;
  final RxBool rememberEventFilter = defaultRememberEventFilter.obs;
  final RxString savedEventFilter = defaultSavedEventFilter.obs;

  SharedPreferences? _prefs;

  /// Kayıtlı değilse kaydedip döner (main.dart kullanır).
  static Future<SettingsService> init() async {
    final c = Get.isRegistered<SettingsService>()
        ? Get.find<SettingsService>()
        : Get.put(SettingsService(), permanent: true);
    await c._load();
    return c;
  }

  /// Ayar servisi her ortamda kayıtlı olmayabilir (örn. testler);
  /// null-güvenli erişim için.
  static SettingsService? tryGet() =>
      Get.isRegistered<SettingsService>() ? Get.find<SettingsService>() : null;

  Future<void> _load() async {
    _prefs ??= await SharedPreferences.getInstance();
    final p = _prefs!;
    personSearchLimit.value = clampPersonSearchLimit(
      p.getInt(_keyPersonSearchLimit) ?? defaultPersonSearchLimit,
    );
    searchDebounceMs.value = clampSearchDebounceMs(
      p.getInt(_keySearchDebounceMs) ?? defaultSearchDebounceMs,
    );
    autoFindCommonTitles.value =
        p.getBool(_keyAutoFindCommonTitles) ?? defaultAutoFindCommonTitles;
    rememberEventFilter.value =
        p.getBool(_keyRememberEventFilter) ?? defaultRememberEventFilter;
    savedEventFilter.value =
        p.getString(_keySavedEventFilter) ?? defaultSavedEventFilter;
  }

  // ---- Set'ler: clamp + anında kalıcılık ----

  static int clampPersonSearchLimit(int v) =>
      v.clamp(minPersonSearchLimit, maxPersonSearchLimit);

  static int clampSearchDebounceMs(int v) =>
      v.clamp(minSearchDebounceMs, maxSearchDebounceMs);

  Future<void> setPersonSearchLimit(int v) async {
    final value = clampPersonSearchLimit(v);
    if (personSearchLimit.value == value) return;
    personSearchLimit.value = value;
    await _persist(_keyPersonSearchLimit, value);
  }

  Future<void> setSearchDebounceMs(int v) async {
    final value = clampSearchDebounceMs(v);
    if (searchDebounceMs.value == value) return;
    searchDebounceMs.value = value;
    await _persist(_keySearchDebounceMs, value);
  }

  Future<void> setAutoFindCommonTitles(bool v) async {
    if (autoFindCommonTitles.value == v) return;
    autoFindCommonTitles.value = v;
    await _persist(_keyAutoFindCommonTitles, v);
  }

  Future<void> setRememberEventFilter(bool v) async {
    if (rememberEventFilter.value == v) return;
    rememberEventFilter.value = v;
    await _persist(_keyRememberEventFilter, v);
    // Hatırlama kapatılırsa kayıtlı filtreyi de sıfırla.
    if (!v) await setSavedEventFilter(defaultSavedEventFilter);
  }

  Future<void> setSavedEventFilter(String filterName) async {
    if (savedEventFilter.value == filterName) return;
    savedEventFilter.value = filterName;
    await _persist(_keySavedEventFilter, filterName);
  }

  Future<void> _persist(String key, Object value) async {
    try {
      _prefs ??= await SharedPreferences.getInstance();
      if (value is int) {
        await _prefs!.setInt(key, value);
      } else if (value is bool) {
        await _prefs!.setBool(key, value);
      } else if (value is String) {
        await _prefs!.setString(key, value);
      }
    } catch (_) {
      // Yazılamazsa ayar oturum boyunca bellekte kalır.
    }
  }

  /// "Kim Bu?" rekorlarını kalıcı depodan siler. Bellekteki haritayı
  /// sıfırlamak controller tarafında yapılır (resetBestScores).
  Future<int> clearQuizBestScores() async {
    try {
      _prefs ??= await SharedPreferences.getInstance();
      final keys = _prefs!
          .getKeys()
          .where((k) => k.startsWith(quizBestPrefix))
          .toList();
      for (final k in keys) {
        await _prefs!.remove(k);
      }
      return keys.length;
    } catch (_) {
      return 0;
    }
  }

  /// Tüm ayarları varsayılanlara döndürür (değerler + kalıcı depo).
  Future<void> resetAll() async {
    await setPersonSearchLimit(defaultPersonSearchLimit);
    await setSearchDebounceMs(defaultSearchDebounceMs);
    await setAutoFindCommonTitles(defaultAutoFindCommonTitles);
    // rememberEventFilter kapatınca savedEventFilter da sıfırlanır.
    await setRememberEventFilter(defaultRememberEventFilter);
    await setSavedEventFilter(defaultSavedEventFilter);
  }
}
