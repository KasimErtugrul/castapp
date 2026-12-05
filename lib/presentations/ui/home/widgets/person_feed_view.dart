// lib/presentations/ui/home/widgets/person_feed_view.dart
// Tek sekmenin akışı: liste, sonsuz kaydırma alt bilgisi, hata ve boş durumlar.
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/theme/theme_extensions.dart';
import '../../../../data/datasource/remote/remote_datasource.dart';
import '../../common/error_view.dart';
import '../../../controllers/person_list_controller.dart';
import 'person_card_widget.dart';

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

      return RefreshIndicator(
        onRefresh: () => controller.refreshTab(localization),
        child: ListView.builder(
          controller: scrollController,
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 20),
          itemCount: items.length + (showFooter ? 1 : 0),
          itemBuilder: (context, index) {
            if (index == items.length) {
              return _buildFooter(context, isMoreLoading, localization);
            }

            final person = items[index];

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
