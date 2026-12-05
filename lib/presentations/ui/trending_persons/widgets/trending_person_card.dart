// lib/presentations/ui/trending_persons/widgets/trending_person_card.dart
// Trend kişiler bölümündeki tek kişi kartı: dik profil görseli + ad +
// departman. Ana sayfadaki yatay listede kullanılır; karta basınca kişi
// detay sayfası açılır.
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../app/theme/theme_extensions.dart';
import '../../../../data/models/trending_person_model.dart';
import '../../common/tmdb_image.dart';

class TrendingPersonCard extends StatelessWidget {
  const TrendingPersonCard({super.key, required this.person});

  final TrendingPerson person;

  void _openDetail() {
    if (person.id <= 0) return;
    Get.toNamed('${AppRoutes.personDetail}?personId=${person.id}');
  }

  @override
  Widget build(BuildContext context) {
    final department = person.knownForDepartment?.trim() ?? '';
    final hasDepartment = department.isNotEmpty;

    return GestureDetector(
      onTap: _openDetail,
      child: SizedBox(
        width: 116,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 116,
                  height: 168,
                  child: TmdbImage(
                    path: person.profilePath,
                    size: 'w185',
                    icon: Icons.person_outline,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              SizedBox(
                width: 116,
                child: Text(
                  person.name.isNotEmpty ? person.name : 'İsimsiz kişi',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: context.scheme.onSurface,
                    height: 1.2,
                  ),
                ),
              ),
              if (hasDepartment)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: SizedBox(
                    width: 116,
                    child: Text(
                      department,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        color: context.scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
