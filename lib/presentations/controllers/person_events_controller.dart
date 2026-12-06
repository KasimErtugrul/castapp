// lib/presentations/controllers/person_events_controller.dart
// "Doğum Günleri & Yıl Dönümleri" sayfası: person_month_events view'ını
// çeker; bugünün olayları ile ayın gün gün zaman haritasını üretir.
import 'package:get/get.dart';

import '../../app/settings/settings_service.dart';
import '../../data/datasource/remote/person_events_service.dart';
import '../../data/models/person_month_event_model.dart';

/// Zaman haritasında tek bir güne ait grup.
class PersonEventDayGroup {
  const PersonEventDayGroup({required this.day, required this.events});

  final int day;
  final List<PersonMonthEventModel> events;

  bool get hasToday =>
      events.any((e) => e.isToday);
}

/// Sayfa filtresi: hangi olay türlerinin gösterileceği.
enum PersonEventFilter {
  tumu('Tümü'),
  dogumGunleri('Doğum Günleri'),
  olumYildonumleri('Ölüm Yıldönümleri');

  const PersonEventFilter(this.label);

  final String label;
}

class PersonEventsController extends GetxController {
  PersonEventsController({PersonEventsService? service})
    : _service = service ?? PersonEventsService();

  final PersonEventsService _service;

  final isLoading = false.obs;
  final errorMessage = ''.obs;
  final events = <PersonMonthEventModel>[].obs;

  /// Seçili filtre (varsayılan: tüm olaylar).
  final selectedFilter = PersonEventFilter.tumu.obs;

  @override
  void onInit() {
    super.onInit();
    _loadSavedFilter();
  }

  /// Seçili filtreye uyan olay mı?
  bool _matchesFilter(PersonMonthEventModel e, PersonEventFilter filter) {
    switch (filter) {
      case PersonEventFilter.tumu:
        return true;
      case PersonEventFilter.dogumGunleri:
        return e.isBirthday;
      case PersonEventFilter.olumYildonumleri:
        return e.isDeathAnniversary;
    }
  }

  /// Filtreye göre bugün doğanlar (filtre ölüm yıldönümüyse boş).
  List<PersonMonthEventModel> todayBirthdays({PersonEventFilter? filter}) {
    final f = filter ?? selectedFilter.value;
    if (f == PersonEventFilter.olumYildonumleri) return const [];
    return events.where((e) => e.isBirthday && e.isToday).toList();
  }

  /// Filtreye göre bugün ölüm yıldönümü olanlar (filtre doğum günüyse boş).
  List<PersonMonthEventModel> todayDeathAnniversaries(
    {PersonEventFilter? filter}
  ) {
    final f = filter ?? selectedFilter.value;
    if (f == PersonEventFilter.dogumGunleri) return const [];
    return events.where((e) => e.isDeathAnniversary && e.isToday).toList();
  }

  /// Ayın zaman haritası: event_day'e göre artan, gün içinde
  /// popülerliğe göre azalan gruplar. [filter] verilmezse seçili
  /// filtre uygulanır; filtre sonrası boşalan gün grupları atılır.
  List<PersonEventDayGroup> monthTimeline({PersonEventFilter? filter}) {
    final f = filter ?? selectedFilter.value;
    final byDay = <int, List<PersonMonthEventModel>>{};
    for (final event in events) {
      if (!_matchesFilter(event, f)) continue;
      final day = event.eventDay;
      if (day == null || day < 1 || day > 31) continue;
      byDay.putIfAbsent(day, () => <PersonMonthEventModel>[]).add(event);
    }
    final groups = byDay.entries
        .map(
          (entry) => PersonEventDayGroup(
            day: entry.key,
            events: entry.value
              ..sort((a, b) =>
                  (b.popularity ?? 0).compareTo(a.popularity ?? 0)),
          ),
        )
        .toList()
      ..sort((a, b) => a.day.compareTo(b.day));
    return groups;
  }

  /// Filtre sonrası sayfada hiç olay kalıyor mu?
  bool isFilterEmpty([PersonEventFilter? filter]) {
    final f = filter ?? selectedFilter.value;
    final tb = todayBirthdays(filter: f);
    final td = todayDeathAnniversaries(filter: f);
    return tb.isEmpty && td.isEmpty && monthTimeline(filter: f).isEmpty;
  }

  void setFilter(PersonEventFilter filter) {
    if (selectedFilter.value == filter) return;
    selectedFilter.value = filter;

    // "Filtre tercihini hatırla" açıksa seçimi kalıcıya yaz.
    final settings = SettingsService.tryGet();
    if (settings != null && settings.rememberEventFilter.value) {
      settings.setSavedEventFilter(filter.name);
    }
  }

  /// Kayıtlı filtre tercihini uygular ("Filtre tercihini hatırla" açıksa).
  void _loadSavedFilter() {
    final settings = SettingsService.tryGet();
    if (settings == null || !settings.rememberEventFilter.value) return;
    final restored = PersonEventFilter.values.firstWhere(
      (f) => f.name == settings.savedEventFilter.value,
      orElse: () => PersonEventFilter.tumu,
    );
    selectedFilter.value = restored;
  }

  Future<void> fetchEvents() async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      final result = await _service.fetchMonthEvents();
      events.assignAll(_sorted(result));
    } on PersonEventsException catch (e) {
      errorMessage.value = e.message;
    } catch (_) {
      errorMessage.value = 'Beklenmeyen bir hata oluştu. Tekrar deneyin.';
    } finally {
      isLoading.value = false;
    }
  }

  /// Genel sıralama: önce gün (1..31), sonra popülerlik (azalan).
  /// Popülerlik null/boş gelenler sona alınır.
  List<PersonMonthEventModel> _sorted(List<PersonMonthEventModel> list) {
    final sorted = [...list];
    sorted.sort((a, b) {
      final dayA = a.eventDay ?? 32;
      final dayB = b.eventDay ?? 32;
      if (dayA != dayB) return dayA.compareTo(dayB);
      return (b.popularity ?? 0).compareTo(a.popularity ?? 0);
    });
    return sorted;
  }
}
