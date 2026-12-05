// lib/presentations/controllers/trending_persons_list_controller.dart
// "Tümünü Gör" sayfası controller'ı: TMDB trending/person ucunu sayfa sayfa
// (sonsuz kaydırma) çeker. Pencere başına bir controller örneği kullanılır
// (tag: tagFor(timeWindow)); böylece günün ve haftanın listeleri birbirine
// karışmaz.
import 'package:get/get.dart';

import '../../data/models/trending_person_model.dart';
import '../../domain/repository/person_list_repository.dart';

class TrendingPersonsListController extends GetxController {
  TrendingPersonsListController({
    required this.repository,
    required this.timeWindow,
  });

  final PersonListRepository repository;

  /// Yalnızca "day" / "week" kabul edilir; rota parametresinden gelmeden
  /// önce normalize edilir.
  final String timeWindow;

  static String tagFor(String timeWindow) =>
      'trendingPersonsList_${timeWindow == 'week' ? 'week' : 'day'}';

  final RxList<TrendingPerson> persons = <TrendingPerson>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isLoadingMore = false.obs;
  final RxString errorMessage = ''.obs;
  final RxBool hasMore = false.obs;

  int _nextPage = 1;
  int _totalPages = 1;
  final Set<int> _seenIds = {};

  /// Sayfayı sıfırlayıp ilk sayfayı çeker.
  Future<void> start() async {
    if (isLoading.value) return;
    _reset();
    isLoading.value = true;
    errorMessage.value = '';

    try {
      final pageModel = await repository.getTrendingPersons(timeWindow, 1);
      _absorb(pageModel);
    } catch (e) {
      errorMessage.value = 'Trend kişiler yüklenirken bir hata oluştu.';
    } finally {
      isLoading.value = false;
    }
  }

  /// Sonsuz kaydırma: bir sonraki sayfayı çeker ve listeye ekler.
  Future<void> loadNextPage() async {
    if (isLoading.value ||
        isLoadingMore.value ||
        !hasMore.value ||
        errorMessage.value.isNotEmpty) {
      return;
    }

    isLoadingMore.value = true;
    try {
      final pageModel =
          await repository.getTrendingPersons(timeWindow, _nextPage);
      _absorb(pageModel);
    } catch (e) {
      Get.snackbar(
        'Hata',
        'Sonraki sayfa yüklenemedi, tekrar kaydırın.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoadingMore.value = false;
    }
  }

  /// Pull-to-refresh: listeyi sıfırlayıp ilk sayfayı yeniden çeker.
  Future<void> refresh() async {
    if (isLoading.value || isLoadingMore.value) return;
    _reset();
    await start();
  }

  /// Hata sonrası "Tekrar dene".
  Future<void> retryStart() async {
    errorMessage.value = '';
    await start();
  }

  void _reset() {
    persons.clear();
    _seenIds.clear();
    _nextPage = 1;
    _totalPages = 1;
    hasMore.value = false;
  }

  void _absorb(TrendingPersonModel model) {
    for (final person in model.results) {
      if (_seenIds.add(person.id)) persons.add(person);
    }
    _totalPages = model.totalPages;
    _nextPage = model.page + 1;
    hasMore.value = _nextPage <= _totalPages;
  }
}
