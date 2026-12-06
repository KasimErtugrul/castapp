// lib/presentations/ui/settings/settings_page.dart
// Ayarlar: Görünüm, Video, Ana Sayfa, Arama ve Listeler, Kişi Takvimi,
// Oyun, Veri & Gizlilik, Hakkında. Tüm tercihler SettingsService üzerinden
// anında kalıcılaşır; yıkıcı işlemler (önbellek temizleme, kimlik sıfırlama,
// rekor silme, ayarları sıfırlama) onay diyaloğu ister.
//
// Amaç: uygulamadaki tüm kullanıcıya görünür davranışın tek ekrandan
// kontrol edilebilmesi. Her satırın açıklaması neyi etkilediğini ve
// ne zaman devreye girdiğini belirtir.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../app/settings/settings_service.dart';
import '../../../app/theme/theme_controller.dart';
import '../../../app/theme/theme_extensions.dart';
import '../../../app/utils/page_history_service.dart';
import '../../../data/datasource/local/viewer_id_service.dart';
import '../../../data/models/quiz_models.dart';
import '../../controllers/who_is_this_controller.dart';

/// Sabit sürüm etiketi (package_info bağımlılığı eklememek için).
const String kAppVersion = '1.0.0';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final SettingsService? _settings = SettingsService.tryGet();
  String? _viewerId;
  int _memCacheBytes = 0;
  int _openPageCount = 0;

  @override
  void initState() {
    super.initState();
    _loadViewerId();
    _refreshStats();
  }

  Future<void> _loadViewerId() async {
    final id = await ViewerIdService().getViewerId();
    if (!mounted) return;
    setState(() => _viewerId = id);
  }

  void _refreshStats() {
    if (!mounted) return;
    setState(() {
      _memCacheBytes = PaintingBinding.instance.imageCache.currentSizeBytes;
      _openPageCount = Get.isRegistered<PageHistoryService>()
          ? Get.find<PageHistoryService>().entries.length
          : 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.scheme.surface,
      appBar: AppBar(title: const Text('Ayarlar')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 24),
        children: [
          _buildAppearanceSection(context),
          const SizedBox(height: 14),
          _buildVideoSection(context),
          const SizedBox(height: 14),
          _buildHomeSection(context),
          const SizedBox(height: 14),
          _buildSearchSection(context),
          const SizedBox(height: 14),
          _buildEventFilterSection(context),
          const SizedBox(height: 14),
          _buildGameSection(context),
          const SizedBox(height: 14),
          _buildDataSection(context),
          const SizedBox(height: 14),
          _buildAboutSection(context),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 1. Görünüm
  // ---------------------------------------------------------------------------

  Widget _buildAppearanceSection(BuildContext context) {
    final controller = ThemeController.ensure();

    return _Section(
      icon: Icons.palette_outlined,
      title: 'Görünüm',
      children: [
        const _TileSubtitle(
          'Tema, görsel kalitesi, animasyon ve titreşim tercihleriniz '
          'cihazda kalıcı olarak saklanır.',
        ),
        const SizedBox(height: 10),
        Obx(
          () => _SegmentTile<ThemeMode>(
            title: 'Tema',
            value: controller.mode.value,
            onChanged: (m) => controller.setMode(m),
            segments: const [
              _SegmentOption(
                ThemeMode.system,
                'Sistem',
                icon: Icons.brightness_auto_outlined,
              ),
              _SegmentOption(
                ThemeMode.light,
                'Açık',
                icon: Icons.light_mode_outlined,
              ),
              _SegmentOption(
                ThemeMode.dark,
                'Koyu',
                icon: Icons.dark_mode_outlined,
              ),
            ],
          ),
        ),
        Obx(
          () => _SwitchTile(
            title: 'Saf siyah koyu tema (AMOLED)',
            subtitle:
                'Koyu temada arka planları saf siyaha çeker; OLED '
                'ekranlarda pil tasarrufu sağlar. Açık temada etkisi yoktur.',
            value: controller.amoled.value,
            onChanged: (v) => controller.setAmoled(v),
          ),
        ),
        const Divider(height: 20),
        Obx(
          () => _SegmentTile<String>(
            title: 'Görsel kalitesi',
            value: _settings?.imageQuality.value ?? 'normal',
            onChanged: (v) => _settings?.setImageQuality(v),
            segments: const [
              _SegmentOption('low', 'Düşük'),
              _SegmentOption('normal', 'Normal'),
              _SegmentOption('high', 'Yüksek'),
            ],
          ),
        ),
        const _TileSubtitle(
          'Poster, profil ve arka plan görsellerinin çözünürlüğü. '
          'Düşük: veri tasarrufu ve hızlı yükleme, Yüksek: en net görüntü. '
          'Görseller bir sonraki yüklenişte yeni boyutla gelir; önbelleği '
          'temizlemek anında uygular.',
        ),
        const SizedBox(height: 10),
        Obx(
          () => _SegmentTile<String>(
            title: 'Animasyon hızı',
            value: _settings?.animationSpeed.value ?? 'normal',
            onChanged: (v) => _settings?.setAnimationSpeed(v),
            segments: const [
              _SegmentOption('normal', 'Normal'),
              _SegmentOption('fast', 'Hızlı'),
              _SegmentOption('off', 'Kapalı'),
            ],
          ),
        ),
        const _TileSubtitle(
          'Kart geçişleri, sekme değişimleri ve galeri geçişleri dahil tüm '
          'geçiş animasyonlarını hızlandırır veya tamamen kapatır.',
        ),
        const SizedBox(height: 10),
        Obx(
          () => _SwitchTile(
            title: 'Titreşim geri bildirimi',
            subtitle:
                'Sekme geçişleri ve "Kim Bu?" oyunundaki doğru / yanlış / '
                'ipucu geri bildirimlerinde kısa titreşim gönderir.',
            value: _settings?.hapticFeedback.value ?? true,
            onChanged: (v) => _settings?.setHapticFeedback(v),
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // 2. Video
  // ---------------------------------------------------------------------------

  Widget _buildVideoSection(BuildContext context) {
    if (_settings == null) return const SizedBox.shrink();

    return _Section(
      icon: Icons.play_circle_outline,
      title: 'Video',
      children: [
        const _TileSubtitle(
          'Film ve dizi detaylarındaki fragman / video oynatıcısının '
          'davranışı. Yeni oynatıcı açılışında geçerli olur.',
        ),
        Obx(
          () => _SwitchTile(
            title: 'Videoları otomatik oynat',
            subtitle:
                'Oynatıcı açıldığında seçili video kendiliğinden başlar. '
                'Kapalıyken oynatma düğmesine siz basarsınız.',
            value: _settings.videoAutoplay.value,
            onChanged: (v) => _settings.setVideoAutoplay(v),
          ),
        ),
        Obx(
          () => _SwitchTile(
            title: 'Altyazıları göster',
            subtitle:
                'YouTube altyazısı varsa video üzerinde gösterilir '
                '(varsayılan: kapalı).',
            value: _settings.videoCaptions.value,
            onChanged: (v) => _settings.setVideoCaptions(v),
          ),
        ),
        Obx(
          () => _SwitchTile(
            title: 'Sessiz başlat',
            subtitle:
                'Videolar sesi kapalı başlar; sesi oynatıcıdan açarsınız. '
                'Herkese açık ortamlar için uygundur.',
            value: _settings.videoStartMuted.value,
            onChanged: (v) => _settings.setVideoStartMuted(v),
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // 3. Ana Sayfa
  // ---------------------------------------------------------------------------

  Widget _buildHomeSection(BuildContext context) {
    if (_settings == null) return const SizedBox.shrink();

    return _Section(
      icon: Icons.home_outlined,
      title: 'Ana Sayfa',
      children: [
        const _TileSubtitle(
          'Kişi akışı, sekmeler ve ana sayfa bölümlerinin davranışı.',
        ),
        Obx(
          () => _SegmentTile<String>(
            title: 'Açılış sekmesi',
            value: _settings.homeTabDefault.value,
            onChanged: (v) => _settings.setDefaultHomeTab(v),
            segments: const [
              _SegmentOption('yerli', 'Yerli'),
              _SegmentOption('yabanci', 'Yabancı'),
              _SegmentOption('karisik', 'Karışık'),
            ],
          ),
        ),
        Obx(
          () => _SwitchTile(
            title: 'Son sekmeyi hatırla',
            subtitle:
                'Açılış sekmesi tercihi yerine, uygulamayı son '
                'kapatırken açık olan sekme ile başlar.',
            value: _settings.rememberHomeTab.value,
            onChanged: (v) => _settings.setRememberHomeTab(v),
          ),
        ),
        Obx(() {
          if (!_settings.rememberHomeTab.value) {
            return const SizedBox.shrink();
          }
          return _StatTile(
            icon: Icons.bookmark_outline,
            label: 'Kayıtlı sekme',
            value: _homeTabLabel(_settings.savedHomeTab.value),
            subtitle: 'Uygulama bu sekmeyle açılacak.',
          );
        }),
        const Divider(height: 20),
        Obx(
          () => _SliderTile(
            title: 'Sayfa başına kişi sayısı',
            valueText: '${_settings.homePageSize.value} kişi',
            subtitle:
                'Her sayfada yüklenecek kişi kartı sayısı (5-30). Liste '
                'başına yeni değeri bir sonraki oturumda uygulanır.',
            value: _settings.homePageSize.value.toDouble(),
            min: SettingsService.minHomePageSize.toDouble(),
            max: SettingsService.maxHomePageSize.toDouble(),
            divisions: SettingsService.maxHomePageSize -
                SettingsService.minHomePageSize,
            onChanged: (v) => _settings.setHomePageSize(v.round()),
          ),
        ),
        Obx(
          () => _SwitchTile(
            title: '"Gelecek Filmler" zaman çizelgesi',
            subtitle:
                'Yerli sekmesinde ilk sayfanın altında yatay kaydırmalı '
                'yakın gelecek filmler şeridi gösterilir.',
            value: _settings.showUpcomingTimeline.value,
            onChanged: (v) => _settings.setShowUpcomingTimeline(v),
          ),
        ),
        Obx(
          () => _SwitchTile(
            title: '"Trend Oyuncular" bölümü',
            subtitle:
                'Yabancı sekmesinde ilk sayfanın altında TMDB trend '
                'oyuncu şeridi gösterilir.',
            value: _settings.showTrendingSection.value,
            onChanged: (v) => _settings.setShowTrendingSection(v),
          ),
        ),
        Obx(
          () => _SegmentTile<String>(
            title: 'Trend penceresi',
            value: _settings.trendingWindow.value,
            onChanged: (v) => _settings.setTrendingWindow(v),
            segments: const [
              _SegmentOption('day', 'Günlük'),
              _SegmentOption('week', 'Haftalık'),
            ],
          ),
        ),
        const _TileSubtitle(
          '"Trend Oyuncular" bölümünün açılıştaki zaman penceresi. '
          'Bölüm içinde Günlük / Haftalık geçişi yapabilirsiniz; bu tercih '
          'sadece başlangıç penceresini belirler.',
        ),
      ],
    );
  }

  static String _homeTabLabel(String name) {
    switch (name) {
      case 'yabanci':
        return 'Yabancı';
      case 'karisik':
        return 'Karışık';
      default:
        return 'Yerli';
    }
  }

  // ---------------------------------------------------------------------------
  // 4. Arama ve Listeler
  // ---------------------------------------------------------------------------

  Widget _buildSearchSection(BuildContext context) {
    if (_settings == null) return const SizedBox.shrink();

    return _Section(
      icon: Icons.person_search_outlined,
      title: 'Arama ve Listeler',
      children: [
        const _TileSubtitle(
          'Ortak Yapımlar sayfasındaki kişi arama ve otomatik listeleme '
          'davranışı. Değişiklikler açık ekranlara anında yansır.',
        ),
        Obx(
          () => _SwitchTile(
            title: 'Seçim değişince otomatik ara',
            subtitle:
                'Kişi seçip çıkardığınızda ortak yapımlar otomatik '
                'listelenir. Kapalıyken "Ortak Filmleri Ara" butonunu '
                'sizin basmanız gerekir.',
            value: _settings.autoFindCommonTitles.value,
            onChanged: (v) => _settings.setAutoFindCommonTitles(v),
          ),
        ),
        Obx(
          () => _SliderTile(
            title: 'Otomatik arama gecikmesi',
            valueText: '${_settings.autoSearchDelayMs.value} ms',
            subtitle:
                'Otomatik arama açıksa seçim değişikliğinden sonra '
                'aramanın tetiklenmesi için beklenen süre.',
            value: _settings.autoSearchDelayMs.value.toDouble(),
            min: SettingsService.minAutoSearchDelayMs.toDouble(),
            max: SettingsService.maxAutoSearchDelayMs.toDouble(),
            divisions: (SettingsService.maxAutoSearchDelayMs -
                    SettingsService.minAutoSearchDelayMs) ~/
                100,
            onChanged: (v) =>
                _settings.setAutoSearchDelayMs((v / 100).round() * 100),
          ),
        ),
        const Divider(height: 20),
        const _TileSubtitle(
          'Kişi araması: Ortak Yapımlar arama panelinde geçerlidir. '
          'Hassasiyet değişince açık arama ekranları kendini günceller.',
        ),
        Obx(
          () => _SliderTile(
            title: 'Kişi arama hassasiyeti',
            valueText: '${_settings.searchDebounceMs.value} ms',
            subtitle:
                'Yazmayı bıraktıktan sonra aramanın tetiklenmesi için '
                'beklenen süre. Düşük = anında sonuç, yüksek = daha az istek.',
            value: _settings.searchDebounceMs.value.toDouble(),
            min: SettingsService.minSearchDebounceMs.toDouble(),
            max: SettingsService.maxSearchDebounceMs.toDouble(),
            divisions: (SettingsService.maxSearchDebounceMs -
                    SettingsService.minSearchDebounceMs) ~/
                100,
            onChanged: (v) =>
                _settings.setSearchDebounceMs((v / 100).round() * 100),
          ),
        ),
        Obx(
          () => _SliderTile(
            title: 'Kişi arama sonuç sayısı',
            valueText: '${_settings.personSearchLimit.value} kişi',
            subtitle: 'İsim aramasında listelenecek en fazla kişi.',
            value: _settings.personSearchLimit.value.toDouble(),
            min: SettingsService.minPersonSearchLimit.toDouble(),
            max: SettingsService.maxPersonSearchLimit.toDouble(),
            divisions: (SettingsService.maxPersonSearchLimit -
                    SettingsService.minPersonSearchLimit) ~/
                5,
            onChanged: (v) => _settings.setPersonSearchLimit(v.round()),
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // 5. Kişi Takvimi
  // ---------------------------------------------------------------------------

  Widget _buildEventFilterSection(BuildContext context) {
    if (_settings == null) return const SizedBox.shrink();

    return _Section(
      icon: Icons.event_note_outlined,
      title: 'Kişi Takvimi',
      children: [
        Obx(
          () => _SwitchTile(
            title: 'Filtre tercihini hatırla',
            subtitle:
                'Doğum günleri / ölüm yıldönümleri filtresi sayfayı '
                'tekrar açtığınızda korunur.',
            value: _settings.rememberEventFilter.value,
            onChanged: (v) => _settings.setRememberEventFilter(v),
          ),
        ),
        Obx(() {
          if (!_settings.rememberEventFilter.value) {
            return const SizedBox.shrink();
          }
          return _StatTile(
            icon: Icons.bookmark_outline,
            label: 'Kayıtlı filtre',
            value: _eventFilterLabel(_settings.savedEventFilter.value),
            subtitle: 'Takvim sayfası bu filtreyle açılacak.',
          );
        }),
      ],
    );
  }

  static String _eventFilterLabel(String name) {
    switch (name) {
      case 'dogumGunleri':
        return 'Doğum Günleri';
      case 'olumYildonumleri':
        return 'Ölüm Yıldönümleri';
      default:
        return 'Tümü';
    }
  }

  // ---------------------------------------------------------------------------
  // 6. Oyun (Kim Bu?)
  // ---------------------------------------------------------------------------

  Widget _buildGameSection(BuildContext context) {
    if (_settings == null) return const SizedBox.shrink();

    return _Section(
      icon: Icons.quiz_outlined,
      title: 'Oyun — Kim Bu?',
      children: [
        const _TileSubtitle(
          'Tur yapısı tercihleri yeni başlayan turda geçerli olur; '
          'devam eden bir tur etkilenmez.',
        ),
        Obx(
          () => _SliderTile(
            title: 'Tur soru sayısı',
            valueText: '${_settings.quizRoundSize.value} soru',
            subtitle:
                'Bir turda sorulacak kişi sayısı (5-20). Daha uzun tur, '
                'daha yüksek rekor puanı demektir.',
            value: _settings.quizRoundSize.value.toDouble(),
            min: SettingsService.minQuizRoundSize.toDouble(),
            max: SettingsService.maxQuizRoundSize.toDouble(),
            divisions: SettingsService.maxQuizRoundSize -
                SettingsService.minQuizRoundSize,
            onChanged: (v) => _settings.setQuizRoundSize(v.round()),
          ),
        ),
        Obx(
          () => _SwitchTile(
            title: 'İpuçları',
            subtitle:
                'Soru başına 3 ipucu hakkı: meslek/cinsiyet, şık eleme, '
                'bulanık fotoğraf. Her ipucu puanı düşürür. Kapalıyken '
                'ipucu düğmesi devre dışı kalır ve puanlar tam verilir.',
            value: _settings.quizHintsEnabled.value,
            onChanged: (v) => _settings.setQuizHintsEnabled(v),
          ),
        ),
        const Divider(height: 20),
        const _TileSubtitle('Dört zorluk seviyesindeki en iyi skorlarınız.'),
        for (final level in QuizLevel.values)
          _FutureStatTile<int?>(
            icon: level.icon,
            label: '${level.label} rekoru',
            load: () async {
              // Açık bir controller varsa canlı veriyi göster.
              if (Get.isRegistered<WhoIsThisController>()) {
                return Get.find<WhoIsThisController>().bestScores[level.value];
              }
              return SettingsService.tryGet() == null
                  ? null
                  : _prefsBestFor(level.value);
            },
            emptyText: 'Henüz rekor yok',
          ),
        _ActionTile(
          icon: Icons.restart_alt_outlined,
          title: 'Tüm rekorları sıfırla',
          subtitle: 'Dört zorluk seviyesindeki en iyi skorlarınız silinir.',
          onTap: () => _confirm(
            context,
            title: 'Rekorlar silinsin mi?',
            message:
                'Çaylak, Orta, Uzman ve Filmolog seviyelerindeki tüm '
                'en iyi skorlarınız kalıcı olarak silinecek.',
            actionText: 'Sıfırla',
            onConfirm: () async {
              final count =
                  await SettingsService.tryGet()?.clearQuizBestScores() ?? 0;
              if (Get.isRegistered<WhoIsThisController>()) {
                Get.find<WhoIsThisController>().bestScores.clear();
              }
              _refreshStats();
              Get.snackbar(
                'Rekorlar Sıfırlandı',
                count > 0
                    ? '$count seviyenin rekoru silindi.'
                    : 'Silinecek rekor bulunamadı.',
                snackPosition: SnackPosition.BOTTOM,
              );
            },
          ),
        ),
      ],
    );
  }

  Future<int?> _prefsBestFor(int levelValue) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getInt('${SettingsService.quizBestPrefix}$levelValue');
    } catch (_) {
      return null;
    }
  }

  // ---------------------------------------------------------------------------
  // 7. Veri ve Gizlilik
  // ---------------------------------------------------------------------------

  Widget _buildDataSection(BuildContext context) {
    if (_settings == null) return const SizedBox.shrink();

    return _Section(
      icon: Icons.storage_outlined,
      title: 'Veri ve Gizlilik',
      children: [
        _StatTile(
          icon: Icons.image_outlined,
          label: 'Bellekteki görüntü önbelleği',
          value: _formatBytes(_memCacheBytes),
          subtitle: 'Poster ve profil görsellerinin RAM\'deki boyutu.',
        ),
        _ActionTile(
          icon: Icons.cleaning_services_outlined,
          title: 'Görüntü önbelleğini temizle',
          subtitle:
              'Bellek ve diskteki önbelleklenmiş görseller silinir; '
              '"Görsel kalitesi" tercihi de anında uygulanır.',
          onTap: () async {
            final bytes = _memCacheBytes;
            PaintingBinding.instance.imageCache.clear();
            PaintingBinding.instance.imageCache.clearLiveImages();
            var diskCleared = false;
            try {
              await DefaultCacheManager().emptyCache();
              diskCleared = true;
            } catch (_) {
              // Disk önbelleği silinemezse bellek yine de temizlenir.
            }
            _refreshStats();
            Get.snackbar(
              'Önbellek Temizlendi',
              '${_formatBytes(bytes)} bellek görseli serbest bırakıldı'
                  '${diskCleared ? ', disk önbelleği boşaltıldı' : ''}.',
              snackPosition: SnackPosition.BOTTOM,
            );
          },
        ),
        const Divider(height: 20),
        Obx(
          () => _SwitchTile(
            title: '"Görüldü" bildirimi gönder',
            subtitle:
                'Ana sayfada gördüğünüz kişi kartları sunucuya bildirilir '
                've "görülen kişiler" geçmişiniz güncellenir. Kapatınca '
                'görüntüleme bilgisi hiçbir yerde biriktirilmez.',
            value: _settings.markSeenEnabled.value,
            onChanged: (v) => _settings.setMarkSeenEnabled(v),
          ),
        ),
        Obx(
          () => _SwitchTile(
            title: 'Ayrıntılı günlük kaydı',
            subtitle:
                'Arama ve ortak yapımlar isteklerinin ham yanıtları '
                'geliştirici günlüğüne yazılır. Normal kullanımda '
                'kapalı kalması önerilir.',
            value: _settings.debugLogging.value,
            onChanged: (v) => _settings.setDebugLogging(v),
          ),
        ),
        const Divider(height: 20),
        _ViewerIdTile(
          viewerId: _viewerId,
          onCopied: () => Get.snackbar(
            'Kopyalandı',
            'Cihaz kimliği panoya kopyalandı.',
            snackPosition: SnackPosition.BOTTOM,
          ),
          onReset: () => _confirm(
            context,
            title: 'Cihaz kimliği sıfırlansın mı?',
            message:
                'Yeni bir kimlik üretilir; "görülen kişiler" geçmişiniz '
                'yeni kimlikle sıfırdan başlar. Bu işlem geri alınamaz.',
            actionText: 'Sıfırla',
            onConfirm: () async {
              final newId = await ViewerIdService().reset();
              if (!mounted) return;
              setState(() => _viewerId = newId);
              Get.snackbar(
                'Kimlik Sıfırlandı',
                'Yeni cihaz kimliği üretildi.',
                snackPosition: SnackPosition.BOTTOM,
              );
            },
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // 8. Hakkında
  // ---------------------------------------------------------------------------

  Widget _buildAboutSection(BuildContext context) {
    return _Section(
      icon: Icons.info_outline,
      title: 'Hakkında',
      children: [
        _StatTile(
          icon: Icons.verified_outlined,
          label: 'Sürüm',
          value: kAppVersion,
        ),
        const _StatTile(
          icon: Icons.translate_outlined,
          label: 'İçerik dili',
          value: 'Türkçe (tr-TR)',
          subtitle: 'TMDb içerikleri Türkçe istenir; uygulama dili sabittir.',
        ),
        const _StatTile(
          icon: Icons.cloud_outlined,
          label: 'Veri kaynakları',
          value: 'TMDb + Supabase',
          subtitle: 'Film/kişi verileri TMDb; oyun ve takvim verileri Supabase.',
        ),
        const Padding(
          padding: EdgeInsets.only(top: 8, bottom: 4),
          child: Text(
            'Bu ürün TMDb API\'sini kullanır ancak TMDb tarafından '
            'onaylanmamış veya sertifikalanmamıştır.',
            style: TextStyle(fontSize: 11, fontStyle: FontStyle.italic),
          ),
        ),
        _ActionTile(
          icon: Icons.policy_outlined,
          title: 'Açık kaynak lisansları',
          subtitle: 'Kullanılan paketlerin lisans sayfaları.',
          onTap: () => showLicensePage(
            context: context,
            applicationName: 'CastApp',
            applicationVersion: kAppVersion,
          ),
        ),
        _ActionTile(
          icon: Icons.restart_alt,
          title: 'Tüm ayarları sıfırla',
          subtitle: 'Tüm tercihler varsayılan değerlerine döner.',
          onTap: () => _confirm(
            context,
            title: 'Ayarlar sıfırlansın mı?',
            message:
                'Tema dışındaki tüm tercihler (görünüm, video, ana sayfa, '
                'arama, takvim, oyun, gizlilik) varsayılan değerlerine '
                'döndürülür. Rekorlarınız ve cihaz kimliğiniz korunur.',
            actionText: 'Sıfırla',
            onConfirm: () async {
              await SettingsService.tryGet()?.resetAll();
              Get.snackbar(
                'Ayarlar Sıfırlandı',
                'Tüm tercihler varsayılan değerlerine döndürüldü.',
                snackPosition: SnackPosition.BOTTOM,
              );
            },
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Yardımcılar
  // ---------------------------------------------------------------------------

  Future<void> _confirm(
    BuildContext context, {
    required String title,
    required String message,
    required String actionText,
    required Future<void> Function() onConfirm,
  }) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(actionText),
          ),
        ],
      ),
    );
    if (ok == true) await onConfirm();
  }

  static String _formatBytes(int? bytes) {
    if (bytes == null || bytes <= 0) return '0 B';
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}

// ---------------------------------------------------------------------------
// Bölüm ve satır widget'ları
// ---------------------------------------------------------------------------

class _Section extends StatelessWidget {
  const _Section({
    required this.icon,
    required this.title,
    required this.children,
  });

  final IconData icon;
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: context.scheme.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: context.scheme.outlineVariant.withValues(alpha: 0.4),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 18, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _TileSubtitle extends StatelessWidget {
  const _TileSubtitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 12,
        color: context.scheme.onSurfaceVariant,
      ),
    );
  }
}

class _SwitchTile extends StatelessWidget {
  const _SwitchTile({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      dense: true,
      title: Text(title, style: const TextStyle(fontSize: 14)),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          fontSize: 11.5,
          color: context.scheme.onSurfaceVariant,
        ),
      ),
      value: value,
      onChanged: onChanged,
    );
  }
}

/// Seçenek tanımı: [label] görünen metin, [icon] isteğe bağlı simge.
class _SegmentOption<T> {
  const _SegmentOption(this.value, this.label, {this.icon});

  final T value;
  final String label;
  final IconData? icon;
}

/// Başlıklı segment düğmesi satırı (seçim sağda değer metniyle gösterilir).
class _SegmentTile<T> extends StatelessWidget {
  const _SegmentTile({
    required this.title,
    required this.value,
    required this.segments,
    required this.onChanged,
  });

  final String title;
  final T value;
  final List<_SegmentOption<T>> segments;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontSize: 14)),
        const SizedBox(height: 8),
        SegmentedButton<T>(
          segments: [
            for (final option in segments)
              ButtonSegment<T>(
                value: option.value,
                label: Text(option.label),
                icon: option.icon == null ? null : Icon(option.icon),
              ),
          ],
          selected: {value},
          onSelectionChanged: (selection) => onChanged(selection.first),
        ),
      ],
    );
  }
}

class _SliderTile extends StatelessWidget {
  const _SliderTile({
    required this.title,
    required this.valueText,
    required this.subtitle,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.onChanged,
  });

  final String title;
  final String valueText;
  final String subtitle;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(title, style: const TextStyle(fontSize: 14)),
            ),
            Text(
              valueText,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ],
        ),
        Text(
          subtitle,
          style: TextStyle(
            fontSize: 11.5,
            color: context.scheme.onSurfaceVariant,
          ),
        ),
        Slider(
          value: value.clamp(min, max),
          min: min,
          max: max,
          divisions: divisions,
          onChanged: onChanged,
        ),
      ],
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      dense: true,
      leading: Icon(icon, size: 20, color: context.scheme.onSurfaceVariant),
      title: Text(title, style: const TextStyle(fontSize: 14)),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          fontSize: 11.5,
          color: context.scheme.onSurfaceVariant,
        ),
      ),
      trailing: const Icon(Icons.chevron_right, size: 20),
      onTap: onTap,
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.label,
    required this.value,
    this.subtitle,
  });

  final IconData icon;
  final String label;
  final String value;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      dense: true,
      leading: Icon(icon, size: 20, color: context.scheme.onSurfaceVariant),
      title: Text(label, style: const TextStyle(fontSize: 14)),
      subtitle: subtitle != null
          ? Text(
              subtitle!,
              style: TextStyle(
                fontSize: 11.5,
                color: context.scheme.onSurfaceVariant,
              ),
            )
          : null,
      trailing: Text(
        value,
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
      ),
    );
  }
}

/// Değeri asenkron yüklenen istatistik satırı.
class _FutureStatTile<T> extends StatefulWidget {
  const _FutureStatTile({
    required this.icon,
    required this.label,
    required this.load,
    required this.emptyText,
  });

  final IconData icon;
  final String label;
  final Future<T?> Function() load;
  final String emptyText;

  @override
  State<_FutureStatTile<T>> createState() => _FutureStatTileState<T>();
}

class _FutureStatTileState<T> extends State<_FutureStatTile<T>> {
  T? _value;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    widget.load().then((v) {
      if (!mounted) return;
      setState(() {
        _value = v;
        _loaded = true;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return _StatTile(
      icon: widget.icon,
      label: widget.label,
      value: !_loaded
          ? '…'
          : (_value == null ? widget.emptyText : _value.toString()),
    );
  }
}

/// Cihaz kimliği satırı: göster + kopyala + sıfırla.
class _ViewerIdTile extends StatelessWidget {
  const _ViewerIdTile({
    required this.viewerId,
    required this.onCopied,
    required this.onReset,
  });

  final String? viewerId;
  final VoidCallback onCopied;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      dense: true,
      leading: Icon(
        Icons.fingerprint,
        size: 20,
        color: context.scheme.onSurfaceVariant,
      ),
      title: const Text('Cihaz kimliği', style: TextStyle(fontSize: 14)),
      subtitle: Text(
        viewerId == null
            ? 'Yükleniyor…'
            : '${viewerId!.substring(0, viewerId!.length > 16 ? 16 : viewerId!.length)}…',
        style: TextStyle(
          fontSize: 11.5,
          color: context.scheme.onSurfaceVariant,
        ),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: 'Kopyala',
            icon: const Icon(Icons.copy_outlined, size: 18),
            onPressed: viewerId == null
                ? null
                : () {
                    Clipboard.setData(ClipboardData(text: viewerId!));
                    onCopied();
                  },
          ),
          IconButton(
            tooltip: 'Sıfırla',
            icon: Icon(
              Icons.delete_forever_outlined,
              size: 18,
              color: context.scheme.error,
            ),
            onPressed: onReset,
          ),
        ],
      ),
    );
  }
}
