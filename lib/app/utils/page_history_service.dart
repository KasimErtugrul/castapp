// lib/app/utils/page_history_service.dart
// "Açık Sayfalar" (recents) servisi: Navigator stack'inde o an açık olan
// sayfa route'larını izler, her biri için kart metadata'sı (başlık, alt
// başlık, görsel) tutar; dokunulduğunda popUntil ile tek hamlede o sayfaya
// döner, kart üzerindeki X ile istenen sayfa stack'ten kaldırılabilir.
//
// Kurulum (main.dart):
//   final historyService = Get.put(PageHistoryService(), permanent: true);
//   ...
//   GetMaterialApp(
//     navigatorObservers: [PageHistoryObserver(historyService)],
//     ...
//   );
//
// Sayfalar veri geldikten sonra şunu çağırır (postFrame önerilir):
//   Get.find<PageHistoryService>().upsertMeta(
//     context,
//     title: displayTitle,
//     subtitle: 'Film Detayı',
//     imageUrl: ...,
//   );
//
// Not: Sadece PageRoute'lar izlenir; dialog / bottom sheet / snackbar
// (PopupRoute ve overlay) stack görünümüne karışmaz.
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Stack'teki tek bir açık sayfanın kart verisi.
class PageHistoryEntry {
  PageHistoryEntry({
    required this.route,
    required this.name,
    this.title = '',
    this.subtitle,
    this.imageUrl,
  });

  /// Route nesnesinin kendisi. popUntil/removeRoute için kimlik olarak
  /// kullanılır. Ana sayfa route nesnesi yakalanamadıysa null olabilir;
  /// bu durumda yalnızca "ana sayfaya dön" davranışı geçerlidir.
  final Route? route;

  /// Route adı ('/movieDetail?movieId=5' gibi). En başta observer tarafından
  /// settings.name'den alınır; metadata ile eşleştirmede yedek anahtardır.
  final String name;

  /// Kart başlığı. Sayfa kendi verisiyle günceller (film adı, kişi adı...).
  String title;

  /// Kart alt etiketi ('Film Detayı', 'Kişi Detayı'...).
  String? subtitle;

  /// Kart görseli (poster, backdrop, profil fotoğrafı...).
  String? imageUrl;

  /// Ana sayfa (stack'in en altı) kartı mı?
  bool get isHome => name == '/';

  /// Kartın stack'te en üstteki (o an görünen) sayfa olup olmadığı.
  bool isTop(List<PageHistoryEntry> entries) =>
      entries.isNotEmpty && identical(entries.last, this);
}

/// Navigator stack'ini izleyip [PageHistoryService] ile senkron tutan observer.
class PageHistoryObserver extends NavigatorObserver {
  PageHistoryObserver(this._service);

  final PageHistoryService _service;

  /// Sadece gerçek sayfa route'ları izlenir.
  bool _isTrackable(Route? route) => route is PageRoute;

  @override
  void didPush(Route route, Route? previousRoute) {
    if (!_isTrackable(route)) return;
    _service._onRoutePushed(route);
  }

  @override
  void didPop(Route route, Route? previousRoute) {
    if (!_isTrackable(route)) return;
    _service._onRouteRemoved(route);
  }

  @override
  void didRemove(Route route, Route? previousRoute) {
    if (!_isTrackable(route)) return;
    _service._onRouteRemoved(route);
  }

  @override
  void didReplace({Route? newRoute, Route? oldRoute}) {
    if (!_isTrackable(oldRoute)) return;
    _service._onRouteRemoved(oldRoute!);
    if (_isTrackable(newRoute)) {
      _service._onRoutePushed(newRoute!);
    }
  }
}

class PageHistoryService extends GetxService {
  /// Stack'teki sayfalar (en altta ana sayfa, en üstte o an görünen sayfa).
  /// UI bu listeyi Obx ile dinler.
  final RxList<PageHistoryEntry> entries = <PageHistoryEntry>[].obs;

  /// Gerçek route nesnesi yakalanamamış (henüz observer'a bildirilmemiş)
  /// metadata'lar için geçici deposu. didPush geldiğinde isim eşleşmesiyle
  /// buradan gerçek entry'ye aktarılır.
  final Map<String, _PendingMeta> _pendingMeta = {};

  // ---------------------------------------------------------------------------
  // Observer çağrıları
  // ---------------------------------------------------------------------------

  void _onRoutePushed(Route route) {
    // Route adı olmayan sayfa route'ları (örn. adlandırılmamış
    // MaterialPageRoute) için yedek kimlik üretir; böylece isim boş kalmaz
    // ve panel etiketleri doğru çalışır.
    final name = route.settings.name ?? '/anonPage';
    _removeByRoute(route);

    // İzlenen ilk sayfa ana sayfa değilse, stack'in en altına sentetik bir
    // "Ana Sayfa" kartı koy (initial route için didPush bazı durumlarda
    // observer'a düşmeyebiliyor).
    if (entries.isEmpty && name != '/' && name.isNotEmpty) {
      entries.add(PageHistoryEntry(route: null, name: '/', title: 'Ana Sayfa'));
    }

    final entry = PageHistoryEntry(route: route, name: name);
    _applyPendingMeta(entry);
    entries.add(entry);
  }

  void _onRouteRemoved(Route route) {
    _removeByRoute(route);
  }

  void _removeByRoute(Route route) {
    entries.removeWhere((e) => identical(e.route, route));
  }

  // ---------------------------------------------------------------------------
  // Metadata kaydı (sayfalar çağırır)
  // ---------------------------------------------------------------------------

  /// İçinde bulunulan sayfa için kart metadata'sını yazar. Idempotent'tir;
  /// aynı veriyle tekrar çağrılırsa hiçbir değişiklik yapmaz (gereksiz
  /// rebuild tetiklemez).
  void upsertMeta(
    BuildContext context, {
    required String title,
    String? subtitle,
    String? imageUrl,
  }) {
    final route = ModalRoute.of(context);
    final name = route?.settings.name ?? Get.currentRoute;

    if (route != null) {
      for (final entry in entries) {
        if (identical(entry.route, route)) {
          _updateEntry(entry, title, subtitle, imageUrl);
          return;
        }
      }
    }

    // Route henüz stack listesinde yok: pending olarak sakla, didPush
    // geldiğinde uygulanır.
    _pendingMeta[name] = _PendingMeta(
      title: title,
      subtitle: subtitle,
      imageUrl: imageUrl,
    );

    // Olası yarış durumunda isim eşleşmesiyle de güncellemeyi dene.
    for (final entry in entries) {
      if (entry.name == name && entry.route != null) {
        _updateEntry(entry, title, subtitle, imageUrl);
        return;
      }
    }
  }

  void _applyPendingMeta(PageHistoryEntry entry) {
    final pending = _pendingMeta[entry.name];
    if (pending == null) return;
    _updateEntry(entry, pending.title, pending.subtitle, pending.imageUrl);
    _pendingMeta.remove(entry.name);
  }

  void _updateEntry(
    PageHistoryEntry entry,
    String title,
    String? subtitle,
    String? imageUrl,
  ) {
    final changed = entry.title != title ||
        entry.subtitle != subtitle ||
        entry.imageUrl != imageUrl;
    if (!changed) return;

    entry
      ..title = title
      ..subtitle = subtitle
      ..imageUrl = imageUrl;
    entries.refresh();
  }

  // ---------------------------------------------------------------------------
  // Gezinme eylemleri
  // ---------------------------------------------------------------------------

  /// Karttaki sayfaya tek hamlede döner: hedef route'un üzerindeki tüm
  /// route'ları pop eder. Hedef sayfa state'iyle (scroll, sekmeler) korunur.
  void jumpTo(PageHistoryEntry entry) {
    final navigator = Get.key.currentState;
    if (navigator == null) return;

    final route = entry.route;
    if (route == null) {
      goHome();
      return;
    }

    // Hâlâ stack'te mi? (senkron sorunlarına karşı emniyet)
    final stillThere = entries.any((e) => identical(e.route, route));
    if (!stillThere) return;

    navigator.popUntil((r) => identical(r, route));
  }

  /// Stack'i ana sayfaya kadar temizler (tüm ara sayfalar kapanır).
  void goHome() {
    final navigator = Get.key.currentState;
    if (navigator == null) return;
    navigator.popUntil((r) => r.isFirst);
  }

  /// Tek bir sayfayı stack'ten kaldırır (kart üzerindeki X butonu).
  /// Ana sayfa kaldırılamaz.
  void closePage(PageHistoryEntry entry) {
    if (entry.isHome || entry.route == null) return;
    final navigator = Get.key.currentState;
    if (navigator == null) return;
    final stillThere = entries.any((e) => identical(e.route, entry.route));
    if (!stillThere) return;
    navigator.removeRoute(entry.route!);
  }

  /// Kart etiketi için route adından tür çıkarımı (metadata gelmemişse yedek).
  static String fallbackSubtitle(String name) {
    final base = name.split('?').first;
    if (base == '/' || base.isEmpty) return 'Ana Sayfa';
    switch (base) {
      case '/movieDetail':
        return 'Film Detayı';
      case '/tvSeriesDetail':
        return 'Dizi Detayı';
      case '/tvSeasonDetail':
        return 'Sezon Detayı';
      case '/personDetail':
        return 'Kişi Detayı';
      case '/videoPlayer':
        return 'Video Oynatıcı';
      case '/commonTitles':
        return 'Ortak Yapımlar';
      case '/imageGallery':
        return 'Resim Galerisi';
      case '/movieCollection':
        return 'Film Serisi';
      case '/genreMovies':
        return 'Tür Filmleri';
      case '/whoIsThis':
        return 'Film Oyunu';
      case '/personEvents':
        return 'Kişi Takvimi';
      case '/anonPage':
        return 'Galeri';
      default:
        return 'Sayfa';
    }
  }
}

class _PendingMeta {
  const _PendingMeta({
    required this.title,
    this.subtitle,
    this.imageUrl,
  });

  final String title;
  final String? subtitle;
  final String? imageUrl;
}
