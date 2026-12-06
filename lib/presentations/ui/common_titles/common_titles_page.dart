// lib/presentations/ui/common_titles/common_titles_page.dart
// Ortak Yapımlar sayfası: kişi arama paneli + ortak yapım sonuçları.
// App bar'daki katman butonu "Açık Sayfalar" (recents) panelini açar.
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/theme_extensions.dart';
import '../../../app/utils/page_history_service.dart';
import '../../../data/models/person_search_model.dart';
import '../../controllers/common_titles_controller.dart';
import '../page_stack/page_stack_sheet.dart';
import 'widgets/common_title_card.dart';
import 'widgets/person_search_panel.dart';

class CommonTitlesPage extends StatefulWidget {
  const CommonTitlesPage({super.key});

  @override
  State<CommonTitlesPage> createState() => _CommonTitlesPageState();
}

class _CommonTitlesPageState extends State<CommonTitlesPage> {
  late final CommonTitlesController _controller;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _controller = Get.find<CommonTitlesController>();

    // "Açık Sayfalar" kartını kaydet (build sırasında RxList'e dokunmamak
    // için postFrame ile).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !Get.isRegistered<PageHistoryService>()) return;
      Get.find<PageHistoryService>().upsertMeta(
        context,
        title: 'Ortak Yapımlar',
        subtitle: 'Ortak Yapımlar',
      );
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSelectPerson(PersonSearchModel person) {
    if (_controller.isSelected(person.id)) {
      _controller.removePerson(person.id);
      return;
    }

    if (_controller.isFull) {
      Get.snackbar(
        'Limit Doldu',
        'En fazla ${CommonTitlesController.maxPeople} kişi seçebilirsiniz.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    _controller.addPerson(person);
    _searchController.clear();
    _controller.clearSearch();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.scheme.surface,
      appBar: AppBar(
        title: const Text('Ortak Yapımlar'),
        actions: [
          IconButton(
            icon: const Icon(Icons.layers_outlined),
            tooltip: 'Açık sayfalar',
            onPressed: () => showOpenPagesSheet(context),
          ),
          Obx(() {
            if (_controller.selectedPeople.isEmpty) {
              return const SizedBox.shrink();
            }
            return TextButton(
              onPressed: _controller.clearSelection,
              child: const Text('Seçimi Temizle'),
            );
          }),
        ],
      ),
      body: Obx(() {
        final isLoading = _controller.isLoading.value;
        final error = _controller.errorMessage.value;
        final hasSearched = _controller.hasSearched.value;
        final results = _controller.titles;

        return ListView(
          padding: const EdgeInsets.all(14),
          children: [
            PersonSearchPanel(
              controller: _controller,
              searchController: _searchController,
              onSelectPerson: _onSelectPerson,
            ),
            const SizedBox(height: 14),

            // Ortak Yapım Sonuçları
            if (isLoading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 48),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (error.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: context.scheme.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: context.scheme.outlineVariant),
                ),
                child: Column(
                  children: [
                    Text(
                      error,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: context.scheme.error),
                    ),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: _controller.findCommonTitles,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Tekrar Dene'),
                    ),
                  ],
                ),
              )
            else if (!_controller.canSearch)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 36),
                child: Center(
                  child: Text(
                    'En az ${CommonTitlesController.minPeople} kişi seçtiğinizde ortak filmler listelenecek.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: context.scheme.onSurfaceVariant),
                  ),
                ),
              )
            else if (hasSearched && results.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 36),
                child: Center(
                  child: Text(
                    'Seçilen kişiler için ortak film bulunamadı.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: context.scheme.onSurfaceVariant),
                  ),
                ),
              )
            else ...[
              // Otomatik arama ayardan kapalıysa bekleyen değişikliği
              // kullanıcı elle tetikler.
              if (_controller.hasPendingChanges.value &&
                  !_controller.autoFindEnabled)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: FilledButton.icon(
                    onPressed: _controller.findCommonTitles,
                    icon: const Icon(Icons.search),
                    label: const Text('Ortak Filmleri Ara'),
                  ),
                ),
              if (results.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Text(
                    '${results.length} ortak film bulundu',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: context.scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              for (final item in results) CommonTitleCard(item: item),
            ],
          ],
        );
      }),
    );
  }
}
