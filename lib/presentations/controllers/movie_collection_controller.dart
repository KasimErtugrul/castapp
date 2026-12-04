// lib/presentations/controllers/movie_collection_controller.dart
// Film serisi (koleksiyon) detay controller'ı: TMDB koleksiyon detayını
// (ad, açıklama, serideki filmler) repository üzerinden çeker.
import 'package:get/get.dart';

import '../../data/models/movie_collection_detail_model.dart';
import '../../domain/repository/person_list_repository.dart';

class MovieCollectionController extends GetxController {
  final PersonListRepository repository;

  MovieCollectionController({required this.repository});

  final Rx<MovieCollectionDetailModel?> collection =
      Rx<MovieCollectionDetailModel?>(null);
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  /// Son başarılı çekilen koleksiyonun id'si. Aynı koleksiyon için
  /// gereksiz istek atılmasını önler.
  int? _loadedId;

  /// Koleksiyon zaten yüklü mü (aynı id, hata yok)?
  bool isLoadedFor(int collectionId) =>
      _loadedId == collectionId &&
      collection.value != null &&
      errorMessage.value.isEmpty;

  Future<void> fetchCollectionDetails(int collectionId) async {
    // Devam eden isteği tekrarlama (postFrame + build tetiklemeli
    // çağrılarda çift istek oluşmasını engeller).
    if (isLoading.value) return;
    if (isLoadedFor(collectionId)) return;

    isLoading.value = true;
    errorMessage.value = '';

    try {
      final result = await repository.getMovieCollectionDetails(collectionId);
      collection.value = result;
      _loadedId = collectionId;
    } catch (e) {
      errorMessage.value = 'Failed to fetch movie collection details: $e';
    } finally {
      isLoading.value = false;
    }
  }

  /// Hata sonrası "Tekrar Dene": hatayı temizleyip yeniden çeker.
  Future<void> retryFetch(int collectionId) async {
    errorMessage.value = '';
    await fetchCollectionDetails(collectionId);
  }

  /// Serideki filmleri vizyon tarihine göre artan sıralar; tarihi olmayanlar
  /// listenin sonuna gider (sıra kararlı tutulur).
  List<Part> get sortedParts {
    final list =
        List<Part>.from(collection.value?.parts ?? const <Part>[]);
    list.sort((a, b) {
      final da = a.releaseDate;
      final db = b.releaseDate;
      if (da == null && db == null) return 0;
      if (da == null) return 1;
      if (db == null) return -1;
      return da.compareTo(db);
    });
    return list;
  }
}
