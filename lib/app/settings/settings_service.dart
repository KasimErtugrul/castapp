// lib/app/settings/settings_service.dart
// Merkezi ayar servisi: tüm kullanıcı tercihleri Rx olarak tutulur ve
// shared_preferences'a anında yazılır. main.dart'ta kalıcı olarak
// kaydedilir; sayfalar/controller'lar Get.find ile erişir.
//
// Kapsanan alanlar:
//  - Arama ve listeler (kişi arama limiti, debounce, otomatik arama)
//  - Kişi takvimi (filtre hatırlama)
//  - Görünüm (görsel kalitesi, animasyon hızı, titreşim geri bildirimi)
//  - Video oynatıcı (otomatik oynatma, altyazı, sessiz başlatma)
//  - Ana sayfa (sayfa boyutu, görüldü takibi, bölüm görünürlükleri,
//    sekme tercihleri, trend penceresi)
//  - Oyun (soru sayısı, ipuçları)
//  - Veri ve gizlilik (hata/ayrıntı günlükleri, rekor silme)
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Ayarlardaki animasyon hızına göre süre üretir. Animasyonlu widget'larda
/// `const Duration(milliseconds: X)` yerine `appMotion(X)` kullanılır.
/// "Kapalı" seçiliyken Duration.zero döner (geçişler anında tamamlanır).
Duration appMotion(int milliseconds) {
  final settings = SettingsService.tryGet();
  final speed = settings?.animationSpeed.value ?? 'normal';
  if (speed == 'off') return Duration.zero;
  final factor = speed == 'fast' ? 0.5 : 1.0;
  return Duration(milliseconds: (milliseconds * factor).round());
}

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

  // Görünüm
  /// TMDB görsel kalitesi: 'low' | 'normal' | 'high'.
  static const String defaultImageQuality = 'normal';
  /// Animasyon hızı: 'normal' | 'fast' | 'off'.
  static const String defaultAnimationSpeed = 'normal';
  static const bool defaultHapticFeedback = true;

  // Video oynatıcı
  static const bool defaultVideoAutoplay = true;
  static const bool defaultVideoCaptions = false;
  static const bool defaultVideoStartMuted = false;

  // Ana sayfa
  static const int defaultHomePageSize = 10;
  static const int minHomePageSize = 5;
  static const int maxHomePageSize = 30;
  /// Kartlar görüntülendiğinde sunucuya "görüldü" bildirimi gönderilsin mi?
  static const bool defaultMarkSeenEnabled = true;
  static const bool defaultShowUpcomingTimeline = true;
  static const bool defaultShowTrendingSection = true;
  /// Varsayılan sekme: 'yerli' | 'yabanci' | 'karisik'.
  static const String defaultHomeTab = 'yerli';
  static const bool defaultRememberHomeTab = false;
  static const String defaultSavedHomeTab = '';
  /// Trend Oyuncular bölümünün varsayılan penceresi: 'day' | 'week'.
  static const String defaultTrendingWindow = 'day';

  // Arama
  /// "Ortak Yapımlar" ekranında seçim değişince otomatik arama gecikmesi.
  static const int defaultAutoSearchDelayMs = 500;
  static const int minAutoSearchDelayMs = 200;
  static const int maxAutoSearchDelayMs = 2000;

  // Oyun (Kim Bu?)
  static const int defaultQuizRoundSize = 10;
  static const int minQuizRoundSize = 5;
  static const int maxQuizRoundSize = 20;
  static const bool defaultQuizHintsEnabled = true;

  // Veri ve gizlilik
  /// Ayrıntılı yanıt günlükleri (searchPeople / findCommonTitles).
  static const bool defaultDebugLogging = false;

  // ---- Prefs anahtarları ----
  static const String _keyPersonSearchLimit = 'settings.person_search_limit';
  static const String _keySearchDebounceMs = 'settings.search_debounce_ms';
  static const String _keyAutoFindCommonTitles =
      'settings.auto_find_common_titles';
  static const String _keyRememberEventFilter =
      'settings.remember_event_filter';
  static const String _keySavedEventFilter = 'settings.saved_event_filter';
  static const String _keyImageQuality = 'settings.image_quality';
  static const String _keyAnimationSpeed = 'settings.animation_speed';
  static const String _keyHapticFeedback = 'settings.haptic_feedback';
  static const String _keyVideoAutoplay = 'settings.video_autoplay';
  static const String _keyVideoCaptions = 'settings.video_captions';
  static const String _keyVideoStartMuted = 'settings.video_start_muted';
  static const String _keyHomePageSize = 'settings.home_page_size';
  static const String _keyMarkSeenEnabled = 'settings.mark_seen_enabled';
  static const String _keyShowUpcomingTimeline =
      'settings.show_upcoming_timeline';
  static const String _keyShowTrendingSection = 'settings.show_trending';
  static const String _keyDefaultHomeTab = 'settings.default_home_tab';
  static const String _keyRememberHomeTab = 'settings.remember_home_tab';
  static const String _keySavedHomeTab = 'settings.saved_home_tab';
  static const String _keyTrendingWindow = 'settings.trending_window';
  static const String _keyAutoSearchDelayMs = 'settings.auto_search_delay_ms';
  static const String _keyQuizRoundSize = 'settings.quiz_round_size';
  static const String _keyQuizHintsEnabled = 'settings.quiz_hints_enabled';
  static const String _keyDebugLogging = 'settings.debug_logging';

  /// "Kim Bu?" oyununun rekor anahtar öneki (who_is_this_controller ile aynı).
  static const String quizBestPrefix = 'quiz_best_';

  // ---- Reaktif değerler ----
  final RxInt personSearchLimit = defaultPersonSearchLimit.obs;
  final RxInt searchDebounceMs = defaultSearchDebounceMs.obs;
  final RxBool autoFindCommonTitles = defaultAutoFindCommonTitles.obs;
  final RxBool rememberEventFilter = defaultRememberEventFilter.obs;
  final RxString savedEventFilter = defaultSavedEventFilter.obs;

  final RxString imageQuality = defaultImageQuality.obs;
  final RxString animationSpeed = defaultAnimationSpeed.obs;
  final RxBool hapticFeedback = defaultHapticFeedback.obs;

  final RxBool videoAutoplay = defaultVideoAutoplay.obs;
  final RxBool videoCaptions = defaultVideoCaptions.obs;
  final RxBool videoStartMuted = defaultVideoStartMuted.obs;

  final RxInt homePageSize = defaultHomePageSize.obs;
  final RxBool markSeenEnabled = defaultMarkSeenEnabled.obs;
  final RxBool showUpcomingTimeline = defaultShowUpcomingTimeline.obs;
  final RxBool showTrendingSection = defaultShowTrendingSection.obs;
  final RxString homeTabDefault = defaultHomeTab.obs;
  final RxBool rememberHomeTab = defaultRememberHomeTab.obs;
  final RxString savedHomeTab = defaultSavedHomeTab.obs;
  final RxString trendingWindow = defaultTrendingWindow.obs;

  final RxInt autoSearchDelayMs = defaultAutoSearchDelayMs.obs;

  final RxInt quizRoundSize = defaultQuizRoundSize.obs;
  final RxBool quizHintsEnabled = defaultQuizHintsEnabled.obs;

  final RxBool debugLogging = defaultDebugLogging.obs;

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

    imageQuality.value = normalizeImageQuality(
      p.getString(_keyImageQuality),
    )!;
    animationSpeed.value = normalizeAnimationSpeed(
      p.getString(_keyAnimationSpeed),
    )!;
    hapticFeedback.value =
        p.getBool(_keyHapticFeedback) ?? defaultHapticFeedback;

    videoAutoplay.value = p.getBool(_keyVideoAutoplay) ?? defaultVideoAutoplay;
    videoCaptions.value = p.getBool(_keyVideoCaptions) ?? defaultVideoCaptions;
    videoStartMuted.value =
        p.getBool(_keyVideoStartMuted) ?? defaultVideoStartMuted;

    homePageSize.value = clampHomePageSize(
      p.getInt(_keyHomePageSize) ?? defaultHomePageSize,
    );
    markSeenEnabled.value =
        p.getBool(_keyMarkSeenEnabled) ?? defaultMarkSeenEnabled;
    showUpcomingTimeline.value =
        p.getBool(_keyShowUpcomingTimeline) ?? defaultShowUpcomingTimeline;
    showTrendingSection.value =
        p.getBool(_keyShowTrendingSection) ?? defaultShowTrendingSection;
    homeTabDefault.value = normalizeHomeTab(p.getString(_keyDefaultHomeTab))!;
    rememberHomeTab.value =
        p.getBool(_keyRememberHomeTab) ?? defaultRememberHomeTab;
    savedHomeTab.value = p.getString(_keySavedHomeTab) ?? defaultSavedHomeTab;
    trendingWindow.value = normalizeTrendingWindow(
      p.getString(_keyTrendingWindow),
    )!;

    autoSearchDelayMs.value = clampAutoSearchDelayMs(
      p.getInt(_keyAutoSearchDelayMs) ?? defaultAutoSearchDelayMs,
    );

    quizRoundSize.value = clampQuizRoundSize(
      p.getInt(_keyQuizRoundSize) ?? defaultQuizRoundSize,
    );
    quizHintsEnabled.value =
        p.getBool(_keyQuizHintsEnabled) ?? defaultQuizHintsEnabled;

    debugLogging.value = p.getBool(_keyDebugLogging) ?? defaultDebugLogging;
  }

  // ---- Set'ler: clamp + anında kalıcılık ----

  static int clampPersonSearchLimit(int v) =>
      v.clamp(minPersonSearchLimit, maxPersonSearchLimit);

  static int clampSearchDebounceMs(int v) =>
      v.clamp(minSearchDebounceMs, maxSearchDebounceMs);

  static int clampHomePageSize(int v) =>
      v.clamp(minHomePageSize, maxHomePageSize);

  static int clampAutoSearchDelayMs(int v) =>
      v.clamp(minAutoSearchDelayMs, maxAutoSearchDelayMs);

  static int clampQuizRoundSize(int v) =>
      v.clamp(minQuizRoundSize, maxQuizRoundSize);

  /// Geçersiz kayıt varsa varsayılana döner.
  static String? normalizeImageQuality(String? v) =>
      (v == 'low' || v == 'high') ? v : 'normal';

  /// Geçersiz kayıt varsa varsayılana döner.
  static String? normalizeAnimationSpeed(String? v) =>
      (v == 'fast' || v == 'off') ? v : 'normal';

  /// Geçersiz kayıt varsa varsayılana döner.
  static String? normalizeHomeTab(String? v) =>
      (v == 'yabanci' || v == 'karisik') ? v : 'yerli';

  /// Geçersiz kayıt varsa varsayılana döner.
  static String? normalizeTrendingWindow(String? v) =>
      v == 'week' ? 'week' : 'day';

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

  Future<void> setImageQuality(String v) async {
    final value = normalizeImageQuality(v);
    if (imageQuality.value == value) return;
    imageQuality.value = value!;
    await _persist(_keyImageQuality, value);
  }

  Future<void> setAnimationSpeed(String v) async {
    final value = normalizeAnimationSpeed(v);
    if (animationSpeed.value == value) return;
    animationSpeed.value = value!;
    await _persist(_keyAnimationSpeed, value);
  }

  Future<void> setHapticFeedback(bool v) async {
    if (hapticFeedback.value == v) return;
    hapticFeedback.value = v;
    await _persist(_keyHapticFeedback, v);
  }

  Future<void> setVideoAutoplay(bool v) async {
    if (videoAutoplay.value == v) return;
    videoAutoplay.value = v;
    await _persist(_keyVideoAutoplay, v);
  }

  Future<void> setVideoCaptions(bool v) async {
    if (videoCaptions.value == v) return;
    videoCaptions.value = v;
    await _persist(_keyVideoCaptions, v);
  }

  Future<void> setVideoStartMuted(bool v) async {
    if (videoStartMuted.value == v) return;
    videoStartMuted.value = v;
    await _persist(_keyVideoStartMuted, v);
  }

  Future<void> setHomePageSize(int v) async {
    final value = clampHomePageSize(v);
    if (homePageSize.value == value) return;
    homePageSize.value = value;
    await _persist(_keyHomePageSize, value);
  }

  Future<void> setMarkSeenEnabled(bool v) async {
    if (markSeenEnabled.value == v) return;
    markSeenEnabled.value = v;
    await _persist(_keyMarkSeenEnabled, v);
  }

  Future<void> setShowUpcomingTimeline(bool v) async {
    if (showUpcomingTimeline.value == v) return;
    showUpcomingTimeline.value = v;
    await _persist(_keyShowUpcomingTimeline, v);
  }

  Future<void> setShowTrendingSection(bool v) async {
    if (showTrendingSection.value == v) return;
    showTrendingSection.value = v;
    await _persist(_keyShowTrendingSection, v);
  }

  Future<void> setDefaultHomeTab(String v) async {
    final value = normalizeHomeTab(v);
    if (homeTabDefault.value == value) return;
    homeTabDefault.value = value!;
    await _persist(_keyDefaultHomeTab, value);
  }

  Future<void> setRememberHomeTab(bool v) async {
    if (rememberHomeTab.value == v) return;
    rememberHomeTab.value = v;
    await _persist(_keyRememberHomeTab, v);
    // Hatırlama kapatılırsa kayıtlı sekmeyi de sıfırla.
    if (!v) await setSavedHomeTab(defaultSavedHomeTab);
  }

  Future<void> setSavedHomeTab(String tabName) async {
    if (savedHomeTab.value == tabName) return;
    savedHomeTab.value = tabName;
    await _persist(_keySavedHomeTab, tabName);
  }

  Future<void> setTrendingWindow(String v) async {
    final value = normalizeTrendingWindow(v);
    if (trendingWindow.value == value) return;
    trendingWindow.value = value!;
    await _persist(_keyTrendingWindow, value);
  }

  Future<void> setAutoSearchDelayMs(int v) async {
    final value = clampAutoSearchDelayMs(v);
    if (autoSearchDelayMs.value == value) return;
    autoSearchDelayMs.value = value;
    await _persist(_keyAutoSearchDelayMs, value);
  }

  Future<void> setQuizRoundSize(int v) async {
    final value = clampQuizRoundSize(v);
    if (quizRoundSize.value == value) return;
    quizRoundSize.value = value;
    await _persist(_keyQuizRoundSize, value);
  }

  Future<void> setQuizHintsEnabled(bool v) async {
    if (quizHintsEnabled.value == v) return;
    quizHintsEnabled.value = v;
    await _persist(_keyQuizHintsEnabled, v);
  }

  Future<void> setDebugLogging(bool v) async {
    if (debugLogging.value == v) return;
    debugLogging.value = v;
    await _persist(_keyDebugLogging, v);
  }

  // ---- Görsel kalitesi yardımcısı ----

  /// TMDB boyut merdiveni (küçükten büyüğe). Ayar, istenen boyutu bu
  /// merdiven üzerinde iki adım aşağı ("Düşük") ya da iki adım yukarı
  /// ("Yüksek") kaydırır; "Normal" isteği olduğu gibi bırakır.
  static const List<String> _imageSizeLadder = [
    'w92', 'w154', 'w185', 'w300', 'w342', 'w500', 'w780', 'w1280', 'original',
  ];

  /// İstenen TMDB boyutunu görsel kalitesi tercihine göre uyarlar.
  /// Tanımsız boyutlar ('original', 'wXXX' dışı) olduğu gibi döner.
  static String adjustImageSize(String size) {
    final index = _imageSizeLadder.indexOf(size);
    if (index < 0) return size;
    switch (tryGet()?.imageQuality.value ?? 'normal') {
      case 'low':
        return _imageSizeLadder[(index - 2).clamp(0, _imageSizeLadder.length - 1)];
      case 'high':
        return _imageSizeLadder[(index + 2).clamp(0, _imageSizeLadder.length - 1)];
      default:
        return size;
    }
  }

  // ---- Rekorlar ----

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
  /// Tema tercihi ThemeController'a aittir; burada dokunulmaz.
  Future<void> resetAll() async {
    await setPersonSearchLimit(defaultPersonSearchLimit);
    await setSearchDebounceMs(defaultSearchDebounceMs);
    await setAutoFindCommonTitles(defaultAutoFindCommonTitles);
    // rememberEventFilter kapatınca savedEventFilter da sıfırlanır.
    await setRememberEventFilter(defaultRememberEventFilter);
    await setSavedEventFilter(defaultSavedEventFilter);
    await setImageQuality(defaultImageQuality);
    await setAnimationSpeed(defaultAnimationSpeed);
    await setHapticFeedback(defaultHapticFeedback);
    await setVideoAutoplay(defaultVideoAutoplay);
    await setVideoCaptions(defaultVideoCaptions);
    await setVideoStartMuted(defaultVideoStartMuted);
    await setHomePageSize(defaultHomePageSize);
    await setMarkSeenEnabled(defaultMarkSeenEnabled);
    await setShowUpcomingTimeline(defaultShowUpcomingTimeline);
    await setShowTrendingSection(defaultShowTrendingSection);
    await setDefaultHomeTab(defaultHomeTab);
    // rememberHomeTab kapatınca savedHomeTab da sıfırlanır.
    await setRememberHomeTab(defaultRememberHomeTab);
    await setSavedHomeTab(defaultSavedHomeTab);
    await setTrendingWindow(defaultTrendingWindow);
    await setAutoSearchDelayMs(defaultAutoSearchDelayMs);
    await setQuizRoundSize(defaultQuizRoundSize);
    await setQuizHintsEnabled(defaultQuizHintsEnabled);
    await setDebugLogging(defaultDebugLogging);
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
}
