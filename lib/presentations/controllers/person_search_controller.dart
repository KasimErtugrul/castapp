import 'dart:developer';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../app/settings/settings_service.dart';
import '../../data/models/person_search_model.dart';
import '../../domain/repository/person_list_repository.dart';

class PersonSearchController extends GetxController {
  final PersonListRepository repository;

  PersonSearchController({required this.repository});

  static const int minQueryLength = 2;

  /// Ayar servisi yoksa kullanılacak yedek değerler.
  static const int fallbackResultLimit = 15;
  static const int fallbackDebounceMs = 350;

  /// Kişi arama sonuç sayısı: Ayarlar > Arama > "Kişi arama sonuç sayısı".
  int get resultLimit =>
      SettingsService.tryGet()?.personSearchLimit.value ?? fallbackResultLimit;

  /// Arama tetikleme gecikmesi: Ayarlar > Arama > "Kişi arama hassasiyeti".
  Duration get debounceTime => Duration(
    milliseconds:
        SettingsService.tryGet()?.searchDebounceMs.value ?? fallbackDebounceMs,
  );

  final TextEditingController textController = TextEditingController();

  final RxString query = ''.obs;
  final RxList<PersonSearchModel> results = <PersonSearchModel>[].obs;
  final RxBool isSearching = false.obs;

  final RxBool hasSearched = false.obs;
  final RxString errorMessage = ''.obs;

  int _requestId = 0;
  Worker? _debounceWorker;
  Worker? _debounceSettingsWorker;

  @override
  void onInit() {
    super.onInit();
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

  @override
  void onClose() {
    _debounceWorker?.dispose();
    _debounceSettingsWorker?.dispose();
    textController.dispose();
    super.onClose();
  }

  /// Debounce worker'ını güncel ayarla kurar/yeniden kurar.
  void _armDebounceWorker() {
    _debounceWorker?.dispose();
    _debounceWorker = debounce<String>(
      query,
      (q) => _search(q),
      time: debounceTime,
    );
  }

  void onQueryChanged(String value) {
    final trimmed = value.trim();

    if (trimmed.length < minQueryLength) {
      _requestId++;
      results.clear();
      isSearching.value = false;
      hasSearched.value = false;
      errorMessage.value = '';
    }

    query.value = trimmed;
  }

  void clear() {
    textController.clear();
    onQueryChanged('');
  }

  Future<void> retry() => _search(query.value);

  Future<void> _search(String q) async {
    if (q.length < minQueryLength) return;

    final id = ++_requestId;
    isSearching.value = true;
    errorMessage.value = '';

    try {
      final data = await repository.searchPeople(q, limit: resultLimit);
      if (id != _requestId) return;

      results.assignAll(data);
      hasSearched.value = true;
    } catch (e, stackTrace) {
      log('Error searching people ("$q"): $e', stackTrace: stackTrace);
      if (id != _requestId) return;

      errorMessage.value = 'Arama sırasında bir hata oluştu.';
    } finally {
      if (id == _requestId) isSearching.value = false;
    }
  }
}