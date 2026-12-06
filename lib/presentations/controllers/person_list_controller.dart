// lib/presentation/controllers/person_list_controller.dart
import 'dart:async';
import 'dart:developer';

import 'package:get/get.dart';

import '../../app/settings/settings_service.dart';
import '../../data/datasource/remote/remote_datasource.dart';
import '../../data/models/person_list_model.dart';
import '../../domain/repository/person_list_repository.dart';

class TabFeedState {
  final RxList<PersonListModel> items = <PersonListModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isMoreLoading = false.obs;
  final RxBool hasMoreData = true.obs;

  /// İlk yükleme / yenileme hatası. Boş string = hata yok.
  final RxString errorMessage = ''.obs;

  /// Sayfa sonu (load more) hatası. true iken otomatik yeni istek atılmaz.
  final RxBool loadMoreError = false.obs;

  /// Listeye eklenmiş kişi id'leri (tekrarları ayıklamak için).
  final Set<int> loadedIds = <int>{};

  int currentPage = 1;

  /// Pull-to-refresh başarılı olunca artar -> sunucuda yeni bir karıştırma (seed).
  /// Aynı liste oturumu boyunca sabit kalır, böylece sayfalama tutarlıdır.
  int seedNonce = 0;
  bool isInitialized = false;
}

class PersonListController extends GetxController {
  final PersonListRepository repository;

  PersonListController({required this.repository});

  // Tab sırası: 0 -> Yerli, 1 -> Yabancı, 2 -> Karışık
  static const List<PersonLocalization> tabLocalizations = [
    PersonLocalization.yerli,
    PersonLocalization.yabanci,
    PersonLocalization.karisik,
  ];

  final RxInt selectedTabIndex = 0.obs;
  int pageSize = 10;

  late final Map<PersonLocalization, TabFeedState> _tabStates = {
    for (final loc in tabLocalizations) loc: TabFeedState(),
  };

  // ---- "Görüldü" takibi ----
  static const Duration _seenFlushDelay = Duration(seconds: 2);
  final Set<int> _pendingSeen = <int>{};
  final Set<int> _inFlightSeen = <int>{};
  final Set<int> _sentSeen = <int>{};
  String _seenDay = _utcDay();
  Timer? _seenTimer;

  static String _utcDay() =>
      DateTime.now().toUtc().toIso8601String().substring(0, 10);

  /// Model'deki kişi id alanı farklı adlandırıldıysa sadece burayı değiştirin.
  static int _idOf(PersonListModel p) => p.personId;

  /// Sekme adları (ayar servisindeki 'yerli' | 'yabanci' | 'karisik'
  /// değerleriyle aynı).
  static const List<String> tabNames = ['yerli', 'yabanci', 'karisik'];

  /// Ayar anahtarındaki sekme adını PersonLocalization'a çevirir.
  static PersonLocalization tabFromName(String name) {
    final index = tabNames.indexOf(name);
    if (index == -1) return PersonLocalization.yerli;
    return tabLocalizations[index];
  }

  /// Sekmenin ayar anahtarına yazılacak adı.
  static String tabNameAt(int index) {
    if (index < 0 || index >= tabNames.length) return 'yerli';
    return tabNames[index];
  }

  TabFeedState stateFor(PersonLocalization localization) {
    return _tabStates[localization]!;
  }

  PersonLocalization localizationAt(int index) {
    if (index < 0 || index >= tabLocalizations.length) {
      return PersonLocalization.yerli;
    }
    return tabLocalizations[index];
  }

  @override
  void onInit() {
    super.onInit();

    final args = Get.arguments;
    final map = args is Map ? args : null;
    final argLocalization = map?['localization'];
    final argPage = map?['page'];
    final argPageSize = map?['pageSize'];

    if (argPageSize is int && argPageSize > 0) {
      pageSize = argPageSize;
    } else {
      // Ayarlar > Ana Sayfa > "Sayfa başına kişi sayısı" tercihi.
      // Geçerli sayfa boyutuyla açık olan liste yeniden başlatılmadan
      // değişmez; yeni oturumda uygulanır.
      pageSize = SettingsService.tryGet()?.homePageSize.value ?? 10;
    }

    if (argLocalization is PersonLocalization) {
      final index = tabLocalizations.indexOf(argLocalization);
      if (index != -1) {
        selectedTabIndex.value = index;
      }
      unawaited(
        fetchPersonList(
          localization: argLocalization,
          page: argPage is int && argPage > 0 ? argPage : 1,
          isInitial: true,
        ),
      );
    } else {
      // Başlangıç sekmesi: "son sekmeyi hatırla" açıksa kayıtlı sekme,
      // kapalıysa "varsayılan sekme" tercihi.
      final settings = SettingsService.tryGet();
      final remembered = settings?.rememberHomeTab.value ?? false;
      final tabName = remembered && (settings?.savedHomeTab.value ?? '').isNotEmpty
          ? settings!.savedHomeTab.value
          : (settings?.homeTabDefault.value ?? 'yerli');
      selectedTabIndex.value = tabLocalizations.indexOf(tabFromName(tabName));
      unawaited(ensureTabLoaded(selectedTabIndex.value));
    }
  }

  @override
  void onClose() {
    _seenTimer?.cancel();
    unawaited(_flushSeen());
    super.onClose();
  }

  void onTabChanged(int index) {
    if (index < 0 || index >= tabLocalizations.length) return;
    selectedTabIndex.value = index;

    // "Son sekmeyi hatırla" açıksa seçimi kalıcılaştır.
    final settings = SettingsService.tryGet();
    if (settings != null && settings.rememberHomeTab.value) {
      unawaited(settings.setSavedHomeTab(tabNameAt(index)));
    }

    unawaited(ensureTabLoaded(index));
  }

  /// Sekme daha önce başarıyla yüklenmediyse yükler (hata sonrası da yeniden dener).
  Future<void> ensureTabLoaded(int index) async {
    final localization = localizationAt(index);
    final state = stateFor(localization);
    if (!state.isInitialized && !state.isLoading.value) {
      await fetchPersonList(
        localization: localization,
        page: 1,
        isInitial: true,
      );
    }
  }

  /// [isInitial] true: listeyi baştan (veya verilen sayfadan) kurar.
  /// [isInitial] false: bir sonraki sayfayı listenin sonuna ekler.
  ///
  /// [pageSize] yalnızca sekme ilk kez yüklenirken uygulanır; sayfalama
  /// ortasında değişirse sunucudaki offset kayar.
  Future<void> fetchPersonList({
    required PersonLocalization localization,
    int? page,
    int? pageSize,
    bool isInitial = false,
    int? seedNonce,
  }) async {
    final state = stateFor(localization);

    if (state.isLoading.value || state.isMoreLoading.value) return;
    if (!isInitial && (!state.hasMoreData.value || state.loadMoreError.value)) {
      return;
    }

    if (pageSize != null && pageSize > 0 && !state.isInitialized) {
      this.pageSize = pageSize;
    }

    final targetPage = isInitial ? (page ?? 1) : (page ?? state.currentPage);
    final targetSeed = seedNonce ?? state.seedNonce;

    if (isInitial) {
      state.isLoading.value = true;
      state.errorMessage.value = '';
      state.loadMoreError.value = false;
    } else {
      state.isMoreLoading.value = true;
    }

    var fetchAnotherPage = false;

    try {
      final result = await repository.getPersonList(
        localization,
        targetPage,
        this.pageSize,
        seedNonce: targetSeed,
      );
      if (isClosed) return;

      // Her şey başarılı: state'i şimdi commit et.
      final fresh = _takeNew(state, result, reset: isInitial);
      if (isInitial) {
        state.seedNonce = targetSeed;
        state.items.assignAll(fresh);
      } else {
        state.items.addAll(fresh);
      }
      state.isInitialized = true;

      final apiHasMore = result.isNotEmpty ? result.last.hasMore : false;
      final hasMore = result.isNotEmpty && apiHasMore != false;

      state.hasMoreData.value = hasMore;
      state.currentPage = hasMore ? targetPage + 1 : targetPage;

      // Sayfa tamamen tekrarlardan oluştuysa UI'da yeni kart oluşmaz ve scroll
      // tetiklenmez; bu yüzden bir sonraki sayfayı kendimiz çekeriz.
      fetchAnotherPage = !isInitial && hasMore && fresh.isEmpty;
    } catch (e, stackTrace) {
      log(
        'Error fetching person list ($localization, page $targetPage): $e',
        stackTrace: stackTrace,
      );
      if (isInitial) {
        state.errorMessage.value = 'Kişiler yüklenirken bir hata oluştu.';
      } else {
        state.loadMoreError.value = true;
      }
    } finally {
      state.isLoading.value = false;
      state.isMoreLoading.value = false;
    }

    if (fetchAnotherPage) {
      await fetchNextPageFor(localization);
    }
  }

  

  Future<void> fetchNextPageFor(PersonLocalization localization) async {
    final state = stateFor(localization);
    if (!state.isInitialized ||
        state.isLoading.value ||
        state.isMoreLoading.value ||
        !state.hasMoreData.value ||
        state.loadMoreError.value) {
      return;
    }

    await fetchPersonList(
      localization: localization,
      page: state.currentPage,
      isInitial: false,
    );
  }

  /// İlk yükleme hatasında "Tekrar dene".
  Future<void> retryInitial(PersonLocalization localization) {
    return fetchPersonList(
      localization: localization,
      page: 1,
      isInitial: true,
    );
  }

  /// Sayfa sonu hatasında "Tekrar dene".
  Future<void> retryLoadMore(PersonLocalization localization) async {
    stateFor(localization).loadMoreError.value = false;
    await fetchNextPageFor(localization);
  }

  /// Pull-to-refresh: yeni seed ile baştan, farklı bir karıştırma getirir.
  /// Seed yalnızca istek başarılı olursa kalıcı olur; hata olursa eski liste
  /// ve eski seed ile sayfalamaya devam edilebilir.
  Future<void> refreshTab(PersonLocalization localization) async {
    final state = stateFor(localization);

    // Devam eden bir istek varken seed değiştirmek sayfaları karıştırır.
    if (state.isLoading.value || state.isMoreLoading.value) return;

    await fetchPersonList(
      localization: localization,
      page: 1,
      isInitial: true,
      seedNonce: state.seedNonce + 1,
    );
  }

  List<PersonListModel> _takeNew(
    TabFeedState state,
    List<PersonListModel> list, {
    bool reset = false,
  }) {
    if (reset) state.loadedIds.clear();
    return list.where((p) => state.loadedIds.add(_idOf(p))).toList();
  }

  // ------------------------------------------------------------------
  // Görüldü takibi
  // ------------------------------------------------------------------

  /// Bir kart ekranda/ekrana yakın oluşturulduğunda çağrılır (ucuz ve idempotent).
  /// Id'ler biriktirilir, 2 sn sonra tek seferde sunucuya gönderilir.
  /// Ayarlar > Gizlilik > "Görüldü bildirimi" kapalıysa hiçbir kayıt
  /// biriktirilmez ve sunucuya hiçbir şey gönderilmez.
  void onPersonShown(int personId) {
    if (!(SettingsService.tryGet()?.markSeenEnabled.value ?? true)) return;

    final today = _utcDay();
    if (today != _seenDay) {
      // Gün değişti: yeni gün için kayıtlar yeniden gönderilebilir.
      _sentSeen.clear();
      _seenDay = today;
    }

    if (_sentSeen.contains(personId) ||
        _pendingSeen.contains(personId) ||
        _inFlightSeen.contains(personId)) {
      return;
    }

    _pendingSeen.add(personId);
    _seenTimer ??= Timer(_seenFlushDelay, () => unawaited(_flushSeen()));
  }

  Future<void> _flushSeen() async {
    _seenTimer?.cancel();
    _seenTimer = null;
    if (_pendingSeen.isEmpty) return;

    final day = _seenDay;
    final ids = _pendingSeen.toList();
    _pendingSeen.clear();
    _inFlightSeen.addAll(ids);

    try {
      await repository.markPeopleSeen(ids);
      // Gönderim sırasında gün değiştiyse bu id'ler yeni güne sayılmaz.
      if (day == _seenDay) _sentSeen.addAll(ids);
    } catch (e) {
      // Başarısız olursa _sentSeen'e eklenmez; kart tekrar görününce yeniden denenir.
      log('Error marking people as seen: $e');
    } finally {
      _inFlightSeen.removeAll(ids);
    }
  }
}