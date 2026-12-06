// lib/presentations/controllers/trending_persons_controller.dart
// Ana sayfa Yabancı tabındaki "Trend Oyuncular" bölümü controller'ı.
// TMDB trending/person ağırlıklı yabancı isimler döndürdüğü için bölüm
// Yabancı tabında gösterilir; TMDB trending/person ucunu günlük (day) /
// haftalık (week) zaman pencereleriyle çeker; her pencere için sonuç
// oturum boyu cache'lenir.
// Hızlı pencere geçişlerinde istekler sıraya girer; bir pencerenin cevabı
// yalnızca o pencere hâlâ seçiliyse listeye yazılır (yarış durumu yok).
// Pull-to-refresh akışından bağımsızdır (Supabase sayfalamasıyla karışmaz).
import 'dart:async';

import 'package:get/get.dart';

import '../../app/settings/settings_service.dart';
import '../../data/models/trending_person_model.dart';
import '../../domain/repository/person_list_repository.dart';

class TrendingPersonsController extends GetxController {
  TrendingPersonsController(this._repository);

  final PersonListRepository _repository;

  /// Geçerli zaman pencereleri.
  static const String windowDay = 'day';
  static const String windowWeek = 'week';

  /// Başlık metni: pencereye göre "Günün / Haftanın Trend Oyuncuları".
  static String titleFor(String timeWindow) =>
      timeWindow == windowWeek
          ? 'Haftanın Trend Oyuncuları'
          : 'Günün Trend Oyuncuları';

  /// Şu an seçili pencere ("day" | "week"). Başlangıç değeri Ayarlar >
  /// Ana Sayfa > "Trend penceresi" tercihiyle belirlenir (Günlük/Haftalık).
  late final RxString timeWindow = RxString(
    SettingsService.tryGet()?.trendingWindow.value ?? windowDay,
  );

  /// Görüntülenen kişi listesi (seçili pencerenin 1. sayfası).
  final RxList<TrendingPerson> persons = <TrendingPerson>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool hasError = false.obs;

  /// Pencere bazlı cache: bir pencere bir kez çekilir, geçişlerde anında
  /// gösterilir.
  final Map<String, List<TrendingPerson>> _cacheByWindow = {};

  /// İsteği sıraya alınmış ama henüz bitmemiş pencereler.
  final Set<String> _pendingWindows = {};

  /// İstekler tek tek yürütülür; aynı anda tek TMDB çağrısı olur.
  Future<void> _loadQueue = Future<void>.value();

  /// Bölüm ilk kez ekrana gelince çağrılır; zaten yüklenmişse dokunmaz.
  Future<void> ensureLoaded() async {
    await _loadWindow(timeWindow.value);
  }

  /// Günlük / haftalık düğmelerinden biri seçilince çağrılır.
  Future<void> selectWindow(String window) async {
    final next = window == windowWeek ? windowWeek : windowDay;
    if (timeWindow.value == next && persons.isNotEmpty) return;
    timeWindow.value = next;
    await _loadWindow(next);
  }

  /// Hata durumunda "Tekrar dene".
  Future<void> retry() async {
    await _loadWindow(timeWindow.value);
  }

  Future<void> _loadWindow(String window) async {
    // Cache'te varsa anında göster.
    if (_cacheByWindow.containsKey(window)) {
      if (timeWindow.value == window) {
        persons.assignAll(_cacheByWindow[window]!);
        hasError.value = false;
        isLoading.value = false;
      }
      return;
    }

    // Bu pencere için istek zaten sıradaysa dokunma; sıraya giren istek
    // tamamlandığında cache dolacak ve seçili pencere güncellenecek.
    if (_pendingWindows.contains(window)) return;

    _pendingWindows.add(window);
    unawaited(_runLoad(window));
  }

  Future<void> _runLoad(String window) async {
    // Devam eden başka bir istek varsa onun bitmesini bekle.
    final previous = _loadQueue;
    final done = Completer<void>();
    _loadQueue = done.future;
    await previous;
    _pendingWindows.remove(window);

    final isCurrentWindow = timeWindow.value == window;
    if (isCurrentWindow) {
      isLoading.value = true;
      hasError.value = false;
    }

    try {
      final result = await _repository.getTrendingPersons(window, 1);
      if (isClosed) return;

      // Aynı kişi iki pencerede de çıkabilir; pencere içinde tekrarı engelle.
      final seen = <int>{};
      final cached = result.results.where((p) => seen.add(p.id)).toList();
      _cacheByWindow[window] = cached;

      // Yanıt gelene kadar pencere değişmişse listeyi yazma; yalnızca
      // cache güncellenir (o pencereye dönüşte anında gösterilir).
      if (timeWindow.value == window) {
        persons.assignAll(cached);
        hasError.value = false;
      }
    } catch (_) {
      if (!isClosed && timeWindow.value == window) {
        hasError.value = true;
      }
    } finally {
      done.complete();
      if (!isClosed && timeWindow.value == window) {
        isLoading.value = false;
      }
    }
  }
}
