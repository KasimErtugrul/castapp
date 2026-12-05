// lib/presentations/ui/person_detail/widgets/profile_header.dart
// AppBar'ın hemen altında duran profil başlığı: avatar, isim, etiketler, istatistikler.
import 'package:flutter/material.dart';

import '../../../../app/theme/theme_extensions.dart';
import '../../../../data/models/person_detail_model.dart';
import '../../common/tag_pill.dart';
import '../../common/tmdb_image.dart';
import '../person_detail_utils.dart';
import 'media_tab.dart';

class PersonProfileHeader extends StatelessWidget {
  const PersonProfileHeader({
    super.key,
    required this.detail,
    required this.displayName,
    required this.departmentText,
    required this.castCount,
    required this.crewCount,
    required this.mediaCount,
  });

  final PersonDetailModel detail;
  final String displayName;
  final String? departmentText;
  final int castCount;
  final int crewCount;
  final int mediaCount;

  @override
  Widget build(BuildContext context) {
    final ageSummary = calculateAgeSummary(detail.birthday, detail.deathday);
    // Avatarına basınca kişinin fotoğraf galerisi açılır: mevcut profil
    // fotoğrafı galeri listesinde yoksa en baştan açılır.
    final galleryItems = personGalleryItems(detail.images);
    final avatarIndex =
        galleryItems.indexWhere((b) => b.filePath == detail.profilePath);

    return Container(
      padding: const EdgeInsets.all(16),
      color: context.scheme.surfaceContainerLowest,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              AvatarBox(
                profilePath: detail.profilePath,
                fallbackText: displayName,
                onTap: galleryItems.isEmpty
                    ? null
                    : () => openPersonGallery(
                          context,
                          items: galleryItems,
                          personName: displayName,
                          initialIndex: avatarIndex >= 0 ? avatarIndex : 0,
                        ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      displayName,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        if (departmentText != null)
                          TagPill(
                            label: departmentText!,
                            bgColor: context.appColors.infoBg,
                            fgColor: context.appColors.infoFg,
                          ),
                        if (detail.popularity != null)
                          TagPill(
                            label:
                                'Popülerlik: ${detail.popularity!.toStringAsFixed(1)}',
                            bgColor: context.appColors.warningBg,
                            fgColor: context.appColors.warningFg,
                          ),
                        if (detail.adult == true)
                          TagPill(
                            label: '18+ / Yetişkin',
                            bgColor: context.appColors.dangerBg,
                            fgColor: context.appColors.dangerFg,
                          ),
                      ],
                    ),
                    if (ageSummary.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        ageSummary,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: context.scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: StatTile(
                  label: 'Oyuncu',
                  value: '$castCount',
                  icon: Icons.theater_comedy_outlined,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: StatTile(
                  label: 'Ekip',
                  value: '$crewCount',
                  icon: Icons.movie_creation_outlined,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: StatTile(
                  label: 'Fotoğraf',
                  value: '$mediaCount',
                  icon: Icons.photo_library_outlined,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Yuvarlak profil avatarı; fotoğraf yoksa baş harf gösterir.
/// Dokunulursa (onTap) fotoğraf galerisi açılır.
class AvatarBox extends StatelessWidget {
  const AvatarBox({
    super.key,
    required this.profilePath,
    required this.fallbackText,
    this.onTap,
  });
  final String? profilePath;
  final String fallbackText;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    final trimmed = profilePath?.trim();
    if (trimmed == null || trimmed.isEmpty) {
      return CircleAvatar(
        radius: 43,
        backgroundColor: context.scheme.surfaceContainerHigh,
        child: Text(
          fallbackText.characters.first.toUpperCase(),
          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
        ),
      );
    }
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: context.scheme.primary.withValues(alpha: 0.2),
            width: 2,
          ),
        ),
        child: ClipOval(
          child: SizedBox(
            width: 86,
            height: 86,
            child: TmdbImage(
              path: trimmed,
              size: 'w342',
              icon: Icons.person,
            ),
          ),
        ),
      ),
    );
  }
}

/// Profil başlığındaki küçük istatistik kutusu (ikon + değer + etiket).
class StatTile extends StatelessWidget {
  const StatTile({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
  });
  final String label;
  final String value;
  final IconData icon;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
      decoration: BoxDecoration(
        color: context.scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: context.scheme.outlineVariant),
      ),
      child: Column(
        children: [
          Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: context.scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
