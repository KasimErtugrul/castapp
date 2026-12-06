// lib/presentations/ui/common_titles/widgets/person_search_panel.dart
// "Kişi Ara ve Seç" paneli: arama alanı, sonuç listesi ve seçili kişi çipleri.
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/theme/theme_extensions.dart';
import '../../../../data/models/person_search_model.dart';
import '../../../controllers/common_titles_controller.dart';
import 'person_avatar.dart';

class PersonSearchPanel extends StatelessWidget {
  const PersonSearchPanel({
    super.key,
    required this.controller,
    required this.searchController,
    required this.onSelectPerson,
  });

  final CommonTitlesController controller;
  final TextEditingController searchController;
  final void Function(PersonSearchModel person) onSelectPerson;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: context.scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(context),
          const SizedBox(height: 10),
          TextField(
            controller: searchController,
            onChanged: controller.updateSearchQuery,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'İsim yazın (ör. Cem Yılmaz, Haluk Bilginer...)',
              prefixIcon: const Icon(Icons.search),
              // searchQuery Obx içinde okunmalı: aksi halde ✕ butonu
              // metin girildikten sonra görünmez.
              suffixIcon: Obx(() {
                if (controller.searchQuery.value.isEmpty) {
                  return const SizedBox.shrink();
                }
                return IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () {
                    searchController.clear();
                    controller.clearSearch();
                  },
                );
              }),
              isDense: true,
              border: const OutlineInputBorder(),
            ),
          ),
          _buildSearchResults(context),
          // Seçili Kişiler
          const SizedBox(height: 12),
          const Text(
            'Seçili Kişiler',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          if (controller.selectedPeople.isEmpty)
            Text(
              'Ortak yapımları görmek için en az ${CommonTitlesController.minPeople} kişi seçin.',
              style: TextStyle(
                fontSize: 13,
                color: context.scheme.onSurfaceVariant,
              ),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final person in controller.selectedPeople)
                  Chip(
                    avatar: PersonAvatar(
                      path: person.profilePath,
                      name: person.name,
                      radius: 12,
                    ),
                    label: Text(person.name),
                    onDeleted: () => controller.removePerson(person.id),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        const Text(
          'Kişi Ara ve Seç',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
        const Spacer(),
        Obx(
          () => Text(
            '${controller.selectedPeople.length} / ${CommonTitlesController.maxPeople} (Min. ${CommonTitlesController.minPeople})',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: controller.canSearch
                  ? context.appColors.successFg
                  : context.scheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSearchResults(BuildContext context) {
    // query'nin okunması da Obx İÇİNDE olmalı; aksi halde isim yazınca
    // sonuç listesi (kişi önerileri) hiç görünmez — searchQuery'yi
    // dinleyen reaktif bir yapı olmadığından panel yeniden çizilmez.
    return Obx(() {
      final query = controller.searchQuery.value;
      if (query.isEmpty) return const SizedBox.shrink();

      final searchResults = controller.searchResults;
      final isSearching = controller.isSearchingPeople.value;
      final searchErr = controller.searchError.value;

      if (query.length < CommonTitlesController.minQueryLength) {
        return Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(
            'Arama için en az ${CommonTitlesController.minQueryLength} karakter yazın.',
            style: TextStyle(
              fontSize: 12,
              color: context.scheme.onSurfaceVariant,
            ),
          ),
        );
      }
      if (isSearching) {
        return const Padding(
          padding: EdgeInsets.symmetric(vertical: 14),
          child: Center(
            child: SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2.2),
            ),
          ),
        );
      }
      if (searchErr.isNotEmpty) {
        return Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(
            searchErr,
            style: TextStyle(fontSize: 13, color: context.scheme.error),
          ),
        );
      }
      if (searchResults.isEmpty) {
        return Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(
            '"$query" için eşleşen kişi bulunamadı.',
            style: TextStyle(
              fontSize: 13,
              color: context.scheme.onSurfaceVariant,
            ),
          ),
        );
      }
      return Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Material(
          color: context.scheme.surfaceContainerLow,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: BorderSide(color: context.scheme.outlineVariant),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 240),
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: searchResults.length,
              separatorBuilder: (_, _) =>
                  Divider(height: 1, color: context.scheme.outlineVariant),
              itemBuilder: (context, index) {
                final person = searchResults[index];
                final checked = controller.isSelected(person.id);
                return ListTile(
                  dense: true,
                  leading: PersonAvatar(
                    path: person.profilePath,
                    name: person.name,
                  ),
                  title: Text(
                    person.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  subtitle: person.popularity != null
                      ? Text(
                          'Popülerlik: ${person.popularity!.toStringAsFixed(1)}',
                          style: TextStyle(
                            fontSize: 12,
                            color: context.scheme.onSurfaceVariant,
                          ),
                        )
                      : null,
                  trailing: Icon(
                    checked ? Icons.check_circle : Icons.add_circle_outline,
                    color: checked
                        ? Theme.of(context).colorScheme.primary
                        : context.scheme.onSurfaceVariant,
                  ),
                  onTap: () => onSelectPerson(person),
                );
              },
            ),
          ),
        ),
      );
    });
  }
}
