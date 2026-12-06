// lib/presentations/controllers/person_events_controller.dart
// "Doğum Günleri & Yıl Dönümleri" sayfası: person_month_events view'ını
// çeker; bugünün olayları ile ayın gün gün zaman haritasını üretir.
import 'package:get/get.dart';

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

class PersonEventsController extends GetxController {
  PersonEventsController({PersonEventsService? service})
    : _service = service ?? PersonEventsService();

  final PersonEventsService _service;

  final isLoading = false.obs;
  final errorMessage = ''.obs;
  final events = <PersonMonthEventModel>[].obs;

  /// Bugün doğanlar (ölüm yıldönümü olmayan).
  List<PersonMonthEventModel> get todayBirthdays => events
      .where((e) => e.isBirthday && e.isToday)
      .toList();

  /// Bugün ölüm yıldönümü olanlar.
  List<PersonMonthEventModel> get todayDeathAnniversaries => events
      .where((e) => e.isDeathAnniversary && e.isToday)
      .toList();

  /// Ayın zaman haritası: event_day'e göre artan, gün içinde
  /// popülerliğe göre azalan gruplar.
  List<PersonEventDayGroup> get monthTimeline {
    final byDay = <int, List<PersonMonthEventModel>>{};
    for (final event in events) {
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
