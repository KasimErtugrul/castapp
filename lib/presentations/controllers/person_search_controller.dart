import 'dart:developer';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../data/models/person_search_model.dart';
import '../../domain/repository/person_list_repository.dart';

class PersonSearchController extends GetxController {
  final PersonListRepository repository;

  PersonSearchController({required this.repository});

  static const int minQueryLength = 2;
  static const int resultLimit = 15;
  static const Duration debounceTime = Duration(milliseconds: 350);

  final TextEditingController textController = TextEditingController();

  final RxString query = ''.obs;
  final RxList<PersonSearchModel> results = <PersonSearchModel>[].obs;
  final RxBool isSearching = false.obs;

  final RxBool hasSearched = false.obs;
  final RxString errorMessage = ''.obs;

  int _requestId = 0;
  Worker? _debounceWorker;

  @override
  void onInit() {
    super.onInit();
    _debounceWorker = debounce<String>(
      query,
      (q) => _search(q),
      time: debounceTime,
    );
  }

  @override
  void onClose() {
    _debounceWorker?.dispose();
    textController.dispose();
    super.onClose();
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