// lib/presentation/controllers/person_detail_controller.dart
import 'dart:developer';

import 'package:get/get.dart';

import '../../data/models/person_detail_model.dart';
import '../../domain/repository/person_list_repository.dart';

class PersonDetailController extends GetxController {
  final PersonListRepository repository;

  PersonDetailController({required this.repository});

  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final Rx<PersonDetailModel?> personDetail = Rx<PersonDetailModel?>(null);

  int? _activePersonId;
  int _requestSeq = 0; // eski isteklerin sonucunu yok saymak için

  Future<void> ensureLoaded(int personId) async {
    if (personId <= 0) {
      _requestSeq++;
      _activePersonId = null;
      personDetail.value = null;
      isLoading.value = false;
      errorMessage.value = 'Geçersiz kişi ID.';
      return;
    }

    if (_activePersonId == personId &&
        (isLoading.value || personDetail.value != null)) {
      return;
    }

    await fetchPersonDetails(personId);
  }

  Future<void> fetchPersonDetails(int personId) async {
    final seq = ++_requestSeq;

    // Başka bir kişiye geçildiyse eski kişinin verisi ekranda kalmasın.
    if (_activePersonId != personId) {
      personDetail.value = null;
    }
    _activePersonId = personId;

    isLoading.value = true;
    errorMessage.value = '';

    try {
      final details = await repository.getPersonDetails(personId);
      if (seq != _requestSeq) return; // araya yeni bir istek girdi

      personDetail.value = details;
    } catch (e, stackTrace) {
      log(
        'Error fetching person details ($personId): $e',
        stackTrace: stackTrace,
      );
      if (seq != _requestSeq) return;

      errorMessage.value = 'Kişi detayları yüklenirken bir hata oluştu.';
    } finally {
      if (seq == _requestSeq) isLoading.value = false;
    }
  }

  /// Hata ekranındaki "Tekrar dene" butonu için.
  Future<void> retry() async {
    final id = _activePersonId;
    if (id == null) return;
    await fetchPersonDetails(id);
  }
}