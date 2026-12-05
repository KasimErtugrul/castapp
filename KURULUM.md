# TV Dizi Detayı — Film Detayı Şablonuyla Tam Zincir

Film detayının birebir şablonuyla TV dizi detayı özelliği: model →
datasource → repository → controller → binding → route → sayfa + 9 bölüm
widget'ı. Tek istekte `append_to_response` ile tüm ek veriler alınır.

## TMDB İsteği

`GET /tv/{series_id}?language=tr-TR&append_to_response=aggregate_credits,credits,episode_groups,external_ids,images,keywords,videos,watch/providers&include_image_language=tr,en,null`

- `aggregate_credits` → rollerin/görevlerin bölüm sayılarıyla geldiği toplu kadro
- `episode_groups` → alternatif bölüm sıralama grupları
- `external_ids`, `images`, `keywords`, `videos` → film detayıyla aynı yapılar
- `watch/providers` → ülke bazlı abonelik/kiralama/satın alma sağlayıcıları

## Yeni Dosyalar

| Dosya | İçerik |
| --- | --- |
| `lib/data/models/tv_series_detail_model.dart` | `TvSeriesDetailModel` + `TvCreatedBy`, `TvEpisode`, `TvNetwork`, `TvSeason`, `TvAggregateCredits` (`TvAggregateCast`/`TvRole`, `TvAggregateCrew`/`TvJob`), `TvEpisodeGroups`, `TvWatchProviders` (`TvProviderCountry`, `TvProvider`). Ortak sınıflar (`Genre`, `Images`, `Backdrop`, `Keywords`, `ExternalIds`, `ProductionCompany`, `ProductionCountry`, `SpokenLanguage`, `Videos`, `MovieDetailResult`, `Credits`, `Cast`) film modelinden import edilir — kod tekrarı yok. |
| `lib/presentations/controllers/tv_series_detail_controller.dart` | `TvSeriesDetailController`: film controller'ıyla aynı desen — `static tagFor(int seriesId) => 'tvSeriesDetail_$seriesId'`, `Rx<TvSeriesDetailModel?>`, `isLoading`, `errorMessage`, `fetchTvSeriesDetails`. |
| `lib/app/bindings/tv_series_detail_bindings.dart` | `Get.parameters['seriesId']` okuyup controller'ı **tag ile** kaydeder (film geçişindeki yükleme göstergesi düzeltmesiyle aynı desen: A dizisi → B dizisi geçişinde B'nin spinner'ı görünür). |
| `lib/presentations/ui/tv_series_detail/tv_series_detail_page.dart` | Film detay sayfasının birebir şablonu: kaydırma dinleyicisi, dinamik app bar + katman butonu, recents kaydı ('Dizi Detayı'), Obx loading/error/data, tag'li `_resolveController()`, `initState` içinde senkron fetch. Callback'ler: `onShare`, `onBookmark`, `onWatchTrailer`, `onOpenExternalUrl`, `onPersonTap`, `onPlayVideo`. |
| `widgets/tv_series_detail_body.dart` | Bölümleri sıralar: hero → konu → kadro → sezonlar → medya → son/sıradaki bölüm → yapım/yayın → bölüm grupları → nerede izlenir → etiketler/bağlantılar. Aggregate credits yoksa normal credits otomatik aynı yapıya çevrilir. |
| `widgets/tv_hero_section.dart` | Backdrop + poster + durum/tip rozetleri + başlık + "X Sezon • Y Bölüm" metası + puan kutusu + türler. Fragman butonu dizide fragman varsa görünür. |
| `widgets/tv_overview_section.dart` | Özet + orijinal dil / menşei ülke / konuşulan diller + yaratıcı(lar). |
| `widgets/tv_credits_section.dart` | Oyuncular/Ekip sekmeleri; oyuncu kartında karakter(ler) + "Bölüm: N", ekip kartında görev(ler) + departman + bölüm sayısı. Kart → Kişi Detayı. |
| `widgets/tv_seasons_section.dart` | Yatay sezon kartları: poster, ad, bölüm sayısı, yıl, puan; 0. sezon "ÖZEL" rozetli. |
| `widgets/tv_episodes_section.dart` | "Son Bölüm" ve "Sıradaki Bölüm" kartları: still görseli, S/B numarası, ad, yayın tarihi, süre, puan, özet. |
| `widgets/tv_production_section.dart` | Yayın ağları (logo + ad + ülke) + yapım şirketleri + ülkeler. |
| `widgets/tv_episode_groups_section.dart` | Bölüm grupları: ad + açıklama + "X bölüm • Y grup". |
| `widgets/tv_watch_providers_section.dart` | "Nerede İzlenir": ülke pilleri (TR öncelikli), abonelik/kiralama/satın alma sağlayıcı logoları, JustWatch bağlantısı. |

Film detayından **paylaşımlı olarak yeniden kullanılanlar** (kopyalanmaz,
import edilir): `MovieMediaSection` (Kareler/Afiş/Logo/Videolar + tam ekran
galeri), `MovieTagsLinksSection` (anahtar kelimeler + IMDb/sosyal bağlantılar),
`PillSegment`/`PillSegmentGroup`, `PersonInitialBox`, `ErrorView`,
`movie_detail_helpers.dart` yardımcıları.

## Güncellenen Dosyalar (mevcut dosyalara ekleme)

1. **`lib/data/datasource/remote/remote_datasource.dart`** — abstract'a
   `Future<TvSeriesDetailModel> getTvSeriesDetails(int seriesId);` eklendi;
   impl raw HTTP ile (repo'daki all-lang videos istek deseniyle aynı:
   Bearer token, 15 sn timeout, 200 kontrolü).
2. **`lib/domain/repository/person_list_repository.dart`** — arayüze aynı
   metod eklendi.
3. **`lib/data/repository/person_list_repository_impl.dart`** — try/catch
   sarmalayıcılı impl eklendi.
4. **`lib/app/routes/app_routes.dart`** — `tvSeriesDetail = '/tvSeriesDetail'`.
5. **`lib/app/routes/app_pages.dart`** — `GetPage` + `TvSeriesDetailBindings()`
   (seriesId query param parse'lı, film route'uyla birebir).
6. **`lib/app/utils/page_history_service.dart`** — `fallbackSubtitle`'a
   `'/tvSeriesDetail' → 'Dizi Detayı'` eklendi.

## Kurulum

19 dosyayı repo yollarıyla birebir kopyalayın (klasördeki yapı aynı):

```bash
cp -r lib/app       <proje>/lib/
cp -r lib/data      <proje>/lib/
cp -r lib/domain    <proje>/lib/
cp -r lib/presentations  <proje>/lib/
```

Not: Bu komutlar güncellenen 6 mevcut dosyanın üzerine de yazar —
`remote_datasource.dart`, repository dosyaları, route'lar ve
`page_history_service.dart` bu teslimatta yalnızca ekleme içerir; mevcut
hiçbir metin değiştirilmedi. Yine de taşımadan önce `git diff` ile
kontrol edebilirsiniz.

## Sayfaya Gidiş

Herhangi bir yerden:

```dart
Get.toNamed(
  '${AppRoutes.tvSeriesDetail}?seriesId=$id',
  arguments: <String, Object?>{'seriesId': id, 'name': seriesName},
);
```

Örneğin `CommonTitleModel.mediaType == 'tv'` olan kartlarda veya kişi
detayındaki dizi kartlarında bu route'u çağırın. Film detayındaki
gibi sayfa parametreli callback'ler de destekler: uygulamaya gömülü
kullanımda `TvSeriesDetailPage(seriesId: ..., onPersonTap: ..., onPlayVideo: ...)`
vererek davranışı devralabilirsiniz.

## Davranış Notları

- **Yükleme göstergesi:** Film detayındaki son düzeltmeyle aynı desen —
  controller dizi başına tag'lidir; A dizisi → B dizisi geçişinde B
  yüklenene kadar `CircularProgressIndicator` görünür, geri dönünce A
  kendi verisiyle anında açılır.
- **next_episode_to_air:** TMDB'de nesnedir; null/bozuk değerlerde güvenli
  şekilde yok sayılır (`is Map` kontrolü).
- **Sandbox'ta `flutter analyze` çalıştırılamadı** (Flutter kurulu değil);
  tüm dosyalar string/interpolasyon duyarlı parantez dengesi kontrolünden
  geçirildi ve mevcut kod desenleriyle birebir uyumlu yazıldı. Analiz
  çıktısında uyarı çıkarsa paylaşırsınız, birlikte temizleriz.
