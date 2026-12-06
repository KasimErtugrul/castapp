// lib/presentations/controllers/multi_search_controller.dart
// TMDB /search/multi arama controller'ı:
// - Yazarken 500ms debounce ile otomatik arama (onSubmitted ile hemen de olur)
// - Sonsuz kaydırma: sayfa sayfa sonuç ekler
// - Tümü / Film / Dizi / Kişi yerel filtresi
// - Son aramalar (shared_preferences, en fazla 8 kayıt)
// - Yarış durumu guard'ı: gecikmiş cevap eski sorguyu ezemez
import 'dart:async';

import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/models/multi_search_model.dart';
import '../../domain/repository/person_list_repository.dart';

class MultiSearchController extends GetxController {
  MultiSearchController({required this.repository});

  final PersonListRepository repository;

  static const int _debounceMs = 500;
  static const int _maxRecentSearches = 8;
  static const String _recentPrefsKey = 'multi_search_recent_queries';

  /// Arama kutusuna yazılan ham metin.
  final RxString query = ''.obs;

  final RxList<MultiSearchResult> results = <MultiSearchResult>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isLoadingMore = false.obs;
  final RxString errorMessage = ''.obs;
  final RxBool hasMore = false.obs;

  /// 'all' | 'movie' | 'tv' | 'person' (yerel filtre).
  final RxString filter = 'all'.obs;

  /// Arama yapıldıktan sonra true: boş ekran yerine "sonuç yok" durumu.
  final RxBool hasSearched = false.obs;

  final RxList<String> recentSearches = <String>[].obs;

  int _nextPage = 1;
  int _totalPages = 1;
  final Set<String> _seenKeys = {};
  int _requestToken = 0;
  Timer? _debounce;

  /// Yerel filtreye uyan sonuçlar.
  List<MultiSearchResult> get filteredResults {
    final f = filter.value;
    if (f == 'all') return results;
    return results.where((r) => r.mediaType == f).toList();
  }

  /// Yazma sırasında çağrılır: debounce'lu arama tetikler.
  void onQueryChanged(String value) {
    query.value = value;
    _debounce?.cancel();
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      _requestToken++;
      _clearResults();
      hasSearched.value = false;
      return;
    }
    _debounce = Timer(const Duration(milliseconds: _debounceMs), () {
      search(trimmed);
    });
  }

  /// Arama kutusunda "tamam" / gönder: debounce beklemeden arar.
  void submitQuery(String value) {
    _debounce?.cancel();
    query.value = value;
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      _requestToken++;
      _clearResults();
      hasSearched.value = false;
      return;
    }
    search(trimmed);
  }

  /// Son arama çubuğuna basınca.
  void searchFromRecent(String value) {
    query.value = value;
    search(value);
  }

  /// Sorgu için sıfırlayıp ilk sayfayı çeker.
  Future<void> search(String rawQuery) async {
    final trimmed = rawQuery.trim();
    if (trimmed.isEmpty) return;

    final token = ++_requestToken;
    _clearResults();
    hasSearched.value = true;
    isLoading.value = true;
    errorMessage.value = '';

    try {
      final model = await repository.searchMulti(trimmed, 1);
      // Cevap gelirken sorgu değiştiyse listeye yazma (yarış durumu guard'ı).
      if (token != _requestToken) return;
      _absorb(model);
      _saveRecentSearch(trimmed);
    } catch (e) {
      if (token != _requestToken) return;
      errorMessage.value = 'Arama yapılamadı, tekrar deneyin.';
    } finally {
      if (token == _requestToken) isLoading.value = false;
    }
  }

  /// Sonsuz kaydırma: bir sonraki sayfayı çeker ve listeye ekler.
  Future<void> loadNextPage() async {
    final trimmed = query.value.trim();
    if (trimmed.isEmpty ||
        isLoading.value ||
        isLoadingMore.value ||
        !hasMore.value) {
      return;
    }

    final token = _requestToken;
    isLoadingMore.value = true;
    try {
      final model = await repository.searchMulti(trimmed, _nextPage);
      if (token != _requestToken) return;
      _absorb(model);
    } catch (e) {
      Get.snackbar(
        'Hata',
        'Sonraki sayfa yüklenemedi, tekrar kaydırın.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      if (token == _requestToken) isLoadingMore.value = false;
    }
  }

  /// Hata sonrası "Tekrar Dene".
  Future<void> retrySearch() async {
    errorMessage.value = '';
    await search(query.value);
  }

  void clearQuery() {
    _debounce?.cancel();
    _requestToken++;
    query.value = '';
    _clearResults();
    hasSearched.value = false;
  }

  void setFilter(String value) {
    if (filter.value == value) return;
    filter.value = value;
  }

  Future<void> clearRecentSearches() async {
    recentSearches.clear();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_recentPrefsKey);
    } catch (_) {
      // Kayıt silinemezse yalnızca bellek listesi temizlenir.
    }
  }

  void _clearResults() {
    results.clear();
    _seenKeys.clear();
    _nextPage = 1;
    _totalPages = 1;
    hasMore.value = false;
  }

  void _absorb(MultiSearchModel model) {
    for (final item in model.results) {
      final key = '${item.mediaType}-${item.id}';
      if (_seenKeys.add(key)) results.add(item);
    }
    _totalPages = model.totalPages;
    _nextPage = model.page + 1;
    hasMore.value = _nextPage <= _totalPages;
  }

  Future<void> _saveRecentSearch(String value) async {
    // Aynı sorgu tekrar yazılırsa en üste taşınır.
    recentSearches.remove(value);
    recentSearches.insert(0, value);
    while (recentSearches.length > _maxRecentSearches) {
      recentSearches.removeLast();
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_recentPrefsKey, recentSearches.toList());
    } catch (_) {
      // Kayıt başarısızsa arama yine de çalışır.
    }
  }

  Future<void> loadRecentSearches() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getStringList(_recentPrefsKey) ?? const [];
      recentSearches.assignAll(saved);
    } catch (_) {
      // Okunamazsa boş liste.
    }
  }

  @override
  void onInit() {
    super.onInit();
    loadRecentSearches();
  }

  @override
  void onClose() {
    _debounce?.cancel();
    super.onClose();
  }
}
