// lib/presentations/ui/trending_persons/widgets/trending_person_list_tile.dart
// "Tümünü Gör" sayfasındaki tek kişi satırı: yuvarlak profil görseli + ad +
// departman + tanınan işlerden ilk birkaç başlık. Satıra basınca kişi
// detay sayfası açılır.
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../app/theme/theme_extensions.dart';
import '../../../../data/models/trending_person_model.dart';
import '../../common/tmdb_image.dart';

class TrendingPersonListTile extends StatelessWidget {
  const TrendingPersonListTile({super.key, required this.person});

  final TrendingPerson person;

  void _openDetail() {
    if (person.id <= 0) return;
    Get.toNamed('${AppRoutes.personDetail}?personId=${person.id}');
  }

  /// Tanınan işlerden en fazla 3 başlığı "·" ile birleştirir.
  String _knownForLabel() {
    final titles = person.knownFor
        .map((item) => item.title.trim())
        .where((title) => title.isNotEmpty)
        .take(3)
        .toList();
    return titles.join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final department = person.knownForDepartment?.trim() ?? '';
    final knownFor = _knownForLabel();

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      color: context.scheme.surfaceContainerLow,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: context.scheme.outlineVariant.withValues(alpha: 0.4),
        ),
      ),
      child: InkWell(
        onTap: _openDetail,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              ClipOval(
                child: SizedBox(
                  width: 56,
                  height: 56,
                  child: TmdbImage(
                    path: person.profilePath,
                    size: 'w185',
                    icon: Icons.person_outline,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      person.name.isNotEmpty ? person.name : 'İsimsiz kişi',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: context.scheme.onSurface,
                      ),
                    ),
                    if (department.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          department,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            color: context.scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    if (knownFor.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          knownFor,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            color: context.scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              Icon(
                Icons.chevron_right,
                size: 22,
                color: context.scheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
