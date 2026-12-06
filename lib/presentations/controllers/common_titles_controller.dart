import 'dart:async';
import 'dart:developer';

import 'package:get/get.dart';

import '../../app/settings/settings_service.dart';
import '../../data/models/common_title_model.dart';
import '../../data/models/person_search_model.dart';
import '../../domain/repository/person_list_repository.dart';

class CommonTitlesController extends GetxController {
  final PersonListRepository repository;

  CommonTitlesController({required this.repository});

  static const int minPeople = 2;
  static const int maxPeople = 10;
  static const int minQueryLength = 2;
  static const int searchLimit = 15;
  static const int resultLimit = 50;
  static const Duration debounceTime = Duration(milliseconds: 400);

  /// Ayarlar > Arama > "Otomatik arama gecikmesi". Ayar servisi yoksa
  /// 500 ms yedeği kullanılır.
  Duration get autoSearchDelay => Duration(
    milliseconds:
        SettingsService.tryGet()?.autoSearchDelayMs.value ?? 500,
  );

  final RxList<PersonSearchModel> selectedPeople = <PersonSearchModel>[].obs;
  final RxList<CommonTitleModel> titles = <CommonTitleModel>[].obs;

  final RxString searchQuery = ''.obs;
  final RxList<PersonSearchModel> searchResults = <PersonSearchModel>[].obs;
  final RxBool isSearchingPeople = false.obs;
  final RxString searchError = ''.obs;

  final RxBool isLoading = false.obs;
  final RxBool hasSearched = false.obs;
  final RxBool hasPendingChanges = false.obs;
  final RxString errorMessage = ''.obs;

  int _requestId = 0;
  int _searchRequestId = 0;
  Worker? _selectionWorker;
  Worker? _searchWorker;
  Worker? _debounceSettingsWorker;
  Timer? _autoSearchTimer;

  bool get canSearch => selectedPeople.length >= minPeople;
  bool get isFull => selectedPeople.length >= maxPeople;
  bool isSelected(int personId) => selectedPeople.any((p) => p.id == personId);

  @override
  void onInit() {
    super.onInit();
    _selectionWorker = ever<List<PersonSearchModel>>(
      selectedPeople,
      (_) => _onSelectionChanged(),
    );
    _armDebounceWorker();

    // Ayarlardan hassasiyet değişirse debounce worker'ı yeniden kur.
    final settings = SettingsService.tryGet();
    if (settings != null) {
      _debounceSettingsWorker = ever<int>(
        settings.searchDebounceMs,
        (_) => _armDebounceWorker(),
      );
    }
  }

  /// Kişi araması debounce worker'ını (mevcut ayarla) kurar/kurar.
  void _armDebounceWorker() {
    _searchWorker?.dispose();
    _searchWorker = debounce<String>(
      searchQuery,
      (q) => unawaited(_performPersonSearch(q)),
      time: effectiveDebounce,
    );
  }

  /// Ayar hesaba katılarak etkin debounce süresi.
  Duration get effectiveDebounce {
    final settings = SettingsService.tryGet();
    if (settings == null) return debounceTime;
    return Duration(milliseconds: settings.searchDebounceMs.value);
  }

  /// Kişi aramasında listelenecek en fazla kişi (ayarlardan).
  int get effectiveSearchLimit =>
      SettingsService.tryGet()?.personSearchLimit.value ?? searchLimit;

  /// Ortak filmler seçim değişince otomatik aransın mı? (ayarlardan)
  bool get autoFindEnabled =>
      SettingsService.tryGet()?.autoFindCommonTitles.value ?? true;

  @override
  void onClose() {
    _selectionWorker?.dispose();
    _searchWorker?.dispose();
    _debounceSettingsWorker?.dispose();
    _autoSearchTimer?.cancel();
    super.onClose();
  }

  void updateSearchQuery(String query) {
    final trimmed = query.trim();
    searchQuery.value = trimmed;

    if (trimmed.length < minQueryLength) {
      _searchRequestId++;
      searchResults.clear();
      searchError.value = '';
      isSearchingPeople.value = false;
    }
  }

  void clearSearch() {
    updateSearchQuery('');
  }

  Future<void> _performPersonSearch(String rawQuery) async {
    final query = rawQuery.trim();
    if (query.length < minQueryLength) {
      searchResults.clear();
      searchError.value = '';
      isSearchingPeople.value = false;
      return;
    }

    final reqId = ++_searchRequestId;
    isSearchingPeople.value = true;
    searchError.value = '';

    try {
      final people =
          await repository.searchPeople(query, limit: effectiveSearchLimit);
      if (reqId != _searchRequestId) return;

      searchResults.assignAll(people);
    } catch (e, stackTrace) {
      log('Error searching people ("$query"): $e', stackTrace: stackTrace);
      if (reqId != _searchRequestId) return;

      searchError.value = 'Kişi ararken bir hata oluştu.';
    } finally {
      if (reqId == _searchRequestId) {
        isSearchingPeople.value = false;
      }
    }
  }

  bool addPerson(PersonSearchModel person) {
    if (isSelected(person.id) || isFull) return false;
    selectedPeople.add(person);
    return true;
  }

  void removePerson(int personId) {
    selectedPeople.removeWhere((p) => p.id == personId);
  }

  bool togglePerson(PersonSearchModel person) {
    if (isSelected(person.id)) {
      removePerson(person.id);
      return true;
    }
    return addPerson(person);
  }

  void clearSelection() => selectedPeople.clear();

  Future<void> findCommonTitles() async {
    if (!canSearch) return;

    final id = ++_requestId;
    isLoading.value = true;
    errorMessage.value = '';

    try {
      final people = List<PersonSearchModel>.from(selectedPeople);
      final data = await repository.findCommonTitles(
        people.map((p) => p.id).toList(),
        limit: resultLimit,
      );
      if (id != _requestId) return;

      // discover/movie with_people=AND olduğu için her film seçilen herkesi içerir.
      titles.assignAll(data.map((t) => t.copyWith(people: people)));
      hasSearched.value = true;
      hasPendingChanges.value = false;
    } catch (e, stackTrace) {
      log('Error finding common titles: $e', stackTrace: stackTrace);
      if (id != _requestId) return;

      errorMessage.value = 'Ortak filmler yüklenirken bir hata oluştu.';
    } finally {
      if (id == _requestId) isLoading.value = false;
    }
  }

  void _onSelectionChanged() {
    _autoSearchTimer?.cancel();

    if (canSearch) {
      hasPendingChanges.value = true;
      errorMessage.value = '';

      // Otomatik arama ayardan kapalıysa kullanıcı "Ortak Filmleri Ara"
      // butonunu kullanır (hasPendingChanges bayrağı sayfada butonu gösterir).
      if (!autoFindEnabled) return;

      // Seçim değişince kısa bir bekleme sonrası otomatik ara.
      _autoSearchTimer = Timer(
        autoSearchDelay,
        () => unawaited(findCommonTitles()),
      );
      return;
    }

    _requestId++;
    hasPendingChanges.value = false;
    titles.clear();
    isLoading.value = false;
    hasSearched.value = false;
    errorMessage.value = '';
  }
}