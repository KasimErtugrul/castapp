// lib/presentations/ui/home/widgets/trending_persons_section.dart
// "Trend Oyuncular" bölümü: TMDB trending/person. Üstte solda pencereye
// göre değişen başlık ("Günün Trend Oyuncuları" / "Haftanın Trend
// Oyuncuları"), sağda Günlük | Haftalık düğmeleri ve en sağda "Tümünü
// Gör" niteliğinde sağ ok bulunur. Altında yatay kaydırmalı kişi
// kartları listelenir.
// Yabancı tabında Supabase 1. sayfasının hemen altında gösterilir
// (TMDB trending ağırlıklı yabancı isimler döndürür).
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../app/theme/theme_extensions.dart';
import '../../../../app/settings/settings_service.dart';
import '../../../controllers/trending_persons_controller.dart';
import '../../trending_persons/widgets/trending_person_card.dart';

class TrendingPersonsSection extends StatefulWidget {
  const TrendingPersonsSection({super.key});

  @override
  State<TrendingPersonsSection> createState() =>
      _TrendingPersonsSectionState();
}

class _TrendingPersonsSectionState extends State<TrendingPersonsSection> {
  TrendingPersonsController? _controller;

  @override
  void initState() {
    super.initState();
    if (Get.isRegistered<TrendingPersonsController>()) {
      _controller = Get.find<TrendingPersonsController>();
      // Bölüm ilk kez oluştuğunda isteği başlat (idempotent: yalnız bir kez).
      _controller!.ensureLoaded();
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    if (controller == null) return const SizedBox.shrink();

    return Obx(() {
      final persons = controller.persons;
      final isLoading = controller.isLoading.value;
      final hasError = controller.hasError.value;
      final timeWindow = controller.timeWindow.value;

      if (isLoading && persons.isEmpty) {
        return const SizedBox(
          height: 260,
          child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
        );
      }

      if (hasError && persons.isEmpty) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Row(
            children: [
              Icon(
                Icons.error_outline,
                size: 18,
                color: context.scheme.onSurfaceVariant,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Trend oyuncular yüklenemedi.',
                  style: TextStyle(
                    fontSize: 13,
                    color: context.scheme.onSurfaceVariant,
                  ),
                ),
              ),
              TextButton(
                onPressed: controller.retry,
                child: const Text('Tekrar dene'),
              ),
            ],
          ),
        );
      }

      if (persons.isEmpty) return const SizedBox.shrink();

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Row(
              children: [
                // Pencereye göre değişen başlık (düğmelerin solunda).
                Expanded(
                  child: Text(
                    TrendingPersonsController.titleFor(timeWindow),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: context.scheme.onSurface,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                _WindowToggle(
                  selected: timeWindow,
                  onSelect: controller.selectWindow,
                ),
                const SizedBox(width: 4),
                // "Tümünü Gör": sayfalamalı trend kişiler sayfası.
                IconButton(
                  tooltip: 'Tümünü gör',
                  icon: Icon(
                    Icons.arrow_forward_ios,
                    size: 18,
                    color: context.scheme.primary,
                  ),
                  onPressed: () => Get.toNamed(
                    '${AppRoutes.trendingPersons}'
                    '?timeWindow=$timeWindow',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 236,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 4),
              itemCount: persons.length,
              itemBuilder: (context, index) =>
                  TrendingPersonCard(person: persons[index]),
            ),
          ),
        ],
      );
    });
  }
}

/// Günlük / Haftalık seçim düğmeleri (segment görünümü).
class _WindowToggle extends StatelessWidget {
  const _WindowToggle({required this.selected, required this.onSelect});

  final String selected;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _windowButton(
            context,
            label: 'Günlük',
            window: TrendingPersonsController.windowDay,
          ),
          _windowButton(
            context,
            label: 'Haftalık',
            window: TrendingPersonsController.windowWeek,
          ),
        ],
      ),
    );
  }

  Widget _windowButton(
    BuildContext context, {
    required String label,
    required String window,
  }) {
    final isSelected = selected == window;
    return GestureDetector(
      onTap: () => onSelect(window),
      child: AnimatedContainer(
        duration: appMotion(180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? context.scheme.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: isSelected
                ? context.scheme.onPrimary
                : context.scheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
