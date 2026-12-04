// lib/presentations/ui/person_detail/widgets/media_tab.dart
// "Medya" sekmesi: kişinin profil fotoğrafları 3 sütunlu grid.
import 'package:flutter/material.dart';

import '../../../../app/theme/theme_extensions.dart';
import '../../../../data/models/person_detail_model.dart';
import '../../common/tmdb_image.dart';

class PersonMediaTab extends StatelessWidget {
  const PersonMediaTab({
    super.key,
    required this.images,
    required this.personName,
    required this.onRefresh,
  });

  final Images? images;
  final String personName;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final profiles = (images?.profiles ?? const <Profile>[])
        .where((p) => p.filePath != null && p.filePath!.trim().isNotEmpty)
        .toList();

    if (profiles.isEmpty) {
      return RefreshIndicator(
        onRefresh: onRefresh,
        child: ListView(
          children: [
            const SizedBox(height: 160),
            Center(
              child: Text(
                'Bu kişiye ait görsel bulunamadı.',
                style: TextStyle(color: context.scheme.outline),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: GridView.builder(
        padding: const EdgeInsets.all(14),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 8,
          mainAxisSpacing: 8,
          childAspectRatio: 2 / 3,
        ),
        itemCount: profiles.length,
        itemBuilder: (context, index) {
          return GestureDetector(
            onTap: () {},
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: TmdbImage(
                path: profiles[index].filePath,
                size: 'w342',
                icon: Icons.person_outline,
              ),
            ),
          );
        },
      ),
    );
  }
}
