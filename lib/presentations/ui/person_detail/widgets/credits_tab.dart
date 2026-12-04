// lib/presentations/ui/person_detail/widgets/credits_tab.dart
// "Yapımlar" sekmesi: filtre çipleri + sıralama menüsü + yapım kartları.
import 'package:flutter/material.dart';

import '../../../../app/theme/theme_extensions.dart';
import '../../../../data/models/person_detail_model.dart';
import '../person_detail_utils.dart';
import 'credit_card.dart';
import 'person_detail_shared.dart';

class PersonCreditsTab extends StatefulWidget {
  const PersonCreditsTab({
    super.key,
    required this.combinedCredits,
    this.birthday,
    required this.onRefresh,
  });

  final CombinedCredits? combinedCredits;
  final DateTime? birthday;
  final Future<void> Function() onRefresh;

  @override
  State<PersonCreditsTab> createState() => _PersonCreditsTabState();
}

class _PersonCreditsTabState extends State<PersonCreditsTab> {
  int _filterIndex = 0;
  CreditSortOption _sortOption = CreditSortOption.newest;

  List<Cast> get _castList => widget.combinedCredits?.cast ?? const <Cast>[];
  List<Cast> get _crewList => widget.combinedCredits?.crew ?? const <Cast>[];

  @override
  Widget build(BuildContext context) {
    final entries = processAndSortCredits(
      castList: _castList,
      crewList: _crewList,
      filterIndex: _filterIndex,
      sortOption: _sortOption,
    );

    return RefreshIndicator(
      onRefresh: widget.onRefresh,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      FilterChipButton(
                        label: 'Tümü (${_castList.length + _crewList.length})',
                        selected: _filterIndex == 0,
                        onTap: () => setState(() => _filterIndex = 0),
                      ),
                      const SizedBox(width: 8),
                      FilterChipButton(
                        label: 'Oyuncu (${_castList.length})',
                        selected: _filterIndex == 1,
                        onTap: () => setState(() => _filterIndex = 1),
                      ),
                      const SizedBox(width: 8),
                      FilterChipButton(
                        label: 'Ekip (${_crewList.length})',
                        selected: _filterIndex == 2,
                        onTap: () => setState(() => _filterIndex = 2),
                      ),
                    ],
                  ),
                ),
              ),
              PopupMenuButton<CreditSortOption>(
                icon: Icon(
                  Icons.sort_rounded,
                  color: context.scheme.onSurfaceVariant,
                ),
                initialValue: _sortOption,
                onSelected: (val) => setState(() => _sortOption = val),
                itemBuilder: (context) => CreditSortOption.values
                    .map(
                      (e) => PopupMenuItem(
                        value: e,
                        child: Text(
                          e.label,
                          style: const TextStyle(fontSize: 14),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (entries.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 60),
              child: Center(
                child: Text(
                  'Bu kategoride yapım bulunamadı.',
                  style: TextStyle(color: context.scheme.outline),
                ),
              ),
            )
          else
            for (final entry in entries)
              PersonCreditCard(entry: entry, birthday: widget.birthday),
        ],
      ),
    );
  }
}
