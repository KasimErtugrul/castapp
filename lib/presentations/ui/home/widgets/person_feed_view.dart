// lib/presentations/ui/home/widgets/person_feed_view.dart
// Tek sekmenin akışı: liste, sonsuz kaydırma alt bilgisi, hata ve boş durumlar.
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/settings/settings_service.dart';
import '../../../../app/theme/theme_extensions.dart';
import '../../../../data/datasource/remote/remote_datasource.dart';
import '../../common/error_view.dart';
import '../../../controllers/person_list_controller.dart';
import 'person_card_widget.dart';
import 'trending_persons_section.dart';
import 'upcoming_movies_timeline.dart';

class PersonFeedView extends StatelessWidget {
  const PersonFeedView({
    super.key,
    required this.controller,
    required this.localization,
    required this.scrollController,
  });

  final PersonListController controller;
  final PersonLocalization localization;
  final ScrollController scrollController;

  @override
  Widget build(BuildContext context) {
    final state = controller.stateFor(localization);

    return Obx(() {
      final items = state.items;
      final isLoading = state.isLoading.value;
      final isMoreLoading = state.isMoreLoading.value;
      final errorMessage = state.errorMessage.value;
      final loadMoreError = state.loadMoreError.value;

      if (isLoading && items.isEmpty) {
        return const Center(child: CircularProgressIndicator());
      }

      if (errorMessage.isNotEmpty && items.isEmpty) {
        return ErrorView(
          message: errorMessage,
          icon: Icons.error_outline,
          retryLabel: 'Tekrar dene',
          onRetry: () => controller.retryInitial(localization),
        );
      }

      if (items.isEmpty) {
        return RefreshIndicator(
          onRefresh: () => controller.refreshTab(localization),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: const [
              SizedBox(height: 220),
              Center(child: Text('Kayıt bulunamadı')),
            ],
          ),
        );
      }

      final showFooter = isMoreLoading || loadMoreError;

      // Ayarlar > Ana Sayfa bölümündeki görünürlük tercihleri. Obx içinde
      // okundukları için tercih değişince liste anında yeniden kurulur.
      final settings = SettingsService.tryGet();
      final showTimelinePref = settings?.showUpcomingTimeline.value ?? true;
      final showTrendingPref = settings?.showTrendingSection.value ?? true;

      // "Gelecek Filmler" bölümü yalnızca Yerli tabında gösterilir:
      // 1. Supabase sayfasının hemen altında, 2. sayfa öğelerinden önce.
      // Konum sabit: controller.pageSize (1. sayfa uzunluğu). 1. sayfa
      // yüklendiğinde liste sonuna düşer, 2. sayfa gelince tam ortaya
      // oturur.
      final timelineInsertIndex =
          (showTimelinePref &&
              localization == PersonLocalization.yerli &&
              controller.pageSize > 0)
          ? (controller.pageSize < items.length
                ? controller.pageSize
                : items.length)
          : -1;
      final hasTimeline = timelineInsertIndex >= 0;

      // "Trend Oyuncular" bölümü yalnızca Yabancı tabında gösterilir:
      // TMDB trending ağırlıklı yabancı isimler döndürdüğü için Yerli'de
      // değil Yabancı'da, 1. Supabase sayfasının hemen altında (2. sayfa
      // öğelerinden önce) yer alır. Konum sabit: controller.pageSize
      // (1. sayfa uzunluğu). 1. sayfa yüklendiğinde liste sonuna düşer,
      // 2. sayfa gelince tam yerine oturur.
      final trendingInsertIndex =
          (showTrendingPref &&
              localization == PersonLocalization.yabanci &&
              controller.pageSize > 0)
          ? (controller.pageSize < items.length
                ? controller.pageSize
                : items.length)
          : -1;
      final hasTrending = trendingInsertIndex >= 0;
      final footerIndex =
          items.length + (hasTimeline ? 1 : 0) + (hasTrending ? 1 : 0);

      return RefreshIndicator(
        onRefresh: () => controller.refreshTab(localization),
        child: ListView.builder(
          controller: scrollController,
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 20),
          itemCount:
              items.length +
              (hasTimeline ? 1 : 0) +
              (hasTrending ? 1 : 0) +
              (showFooter ? 1 : 0),
          itemBuilder: (context, index) {
            if (index == footerIndex) {
              return _buildFooter(context, isMoreLoading, localization);
            }

            if (index == trendingInsertIndex) {
              return const TrendingPersonsSection();
            }

            if (index == timelineInsertIndex) {
              return const UpcomingMoviesTimeline();
            }

            final personIndex =
                index -
                ((hasTimeline && index > timelineInsertIndex) ? 1 : 0) -
                ((hasTrending && index > trendingInsertIndex) ? 1 : 0);
            final person = items[personIndex];

            // Kart oluşturulduğunda "görüldü" olarak işaretle
            // (biriktirilip toplu gönderilir).
            controller.onPersonShown(person.personId);

            return PersonInstagramCard(
              person: person,
              // onTap bilinçli olarak verilmiyor: kart genelindeki boş bir
              // InkWell, poster/bilgi alanındaki detay geçişlerini (film/dizi)
              // gölgelemesin. Detay geçişleri kartın içinde yönetiliyor.
            );
          },
        ),
      );
    });
  }

  Widget _buildFooter(
    BuildContext context,
    bool isMoreLoading,
    PersonLocalization localization,
  ) {
    if (isMoreLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Daha fazla kayıt yüklenemedi.',
            style: TextStyle(
              fontSize: 13,
              color: context.scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 6),
          TextButton.icon(
            onPressed: () => controller.retryLoadMore(localization),
            icon: const Icon(Icons.refresh, size: 18),
            label: const Text('Tekrar dene'),
          ),
        ],
      ),
    );
  }
}
