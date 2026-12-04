// lib/presentations/ui/person_detail/widgets/about_tab.dart
// "Hakkında" sekmesi: biyografi, kişisel bilgiler ve dış bağlantılar.
import 'package:flutter/material.dart';

import '../../../../app/theme/theme_extensions.dart';
import '../../../../data/models/person_detail_model.dart';
import '../../common/tag_pill.dart';
import '../person_detail_utils.dart';
import 'person_detail_shared.dart';

class PersonAboutTab extends StatelessWidget {
  const PersonAboutTab({
    super.key,
    required this.detail,
    required this.onRefresh,
  });

  final PersonDetailModel detail;
  final Future<void> Function() onRefresh;

  List<ExternalEntry> _buildExternalEntries(ExternalIds? ext) {
    if (ext == null) return const [];
    final entries = <ExternalEntry>[];
    void addIfPresent(String label, String? rawValue, IconData icon) {
      final value = rawValue?.trim();
      if (value != null && value.isNotEmpty) {
        entries.add(ExternalEntry(label: label, value: value, icon: icon));
      }
    }

    addIfPresent('IMDb', ext.imdbId, Icons.movie_filter_outlined);
    addIfPresent('Instagram', ext.instagramId, Icons.camera_alt_outlined);
    addIfPresent('TikTok', ext.tiktokId, Icons.music_note_outlined);
    addIfPresent('X / Twitter', ext.twitterId, Icons.alternate_email);
    addIfPresent('YouTube', ext.youtubeId, Icons.play_circle_outline);
    addIfPresent('Facebook', ext.facebookId, Icons.public);
    addIfPresent('Wikidata', ext.wikidataId, Icons.account_tree_outlined);
    return entries;
  }

  @override
  Widget build(BuildContext context) {
    final aliases = (detail.alsoKnownAs ?? [])
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    final bio = detail.biography?.trim();
    final deathText = detail.deathday?.trim();
    final hasDeathday = deathText != null && deathText.isNotEmpty;
    final parsedDeath = hasDeathday ? DateTime.tryParse(deathText) : null;
    final place = detail.placeOfBirth?.trim();
    final hasPlace = place != null && place.isNotEmpty;
    final externalEntries = _buildExternalEntries(detail.externalIds);

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionTitle(
                  title: 'Biyografi',
                  icon: Icons.article_outlined,
                ),
                const SizedBox(height: 10),
                Text(
                  (bio != null && bio.isNotEmpty)
                      ? bio
                      : 'Bu kişi için biyografi bilgisi bulunmuyor.',
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.5,
                    color: (bio != null && bio.isNotEmpty)
                        ? context.scheme.onSurface
                        : context.scheme.outline,
                  ),
                ),
              ],
            ),
          ),
          if (aliases.isNotEmpty) ...[
            const SizedBox(height: 12),
            SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionTitle(
                    title: 'Diğer İsimleri',
                    icon: Icons.translate_outlined,
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final alias in aliases)
                        TagPill(
                          label: alias,
                          bgColor: context.scheme.surfaceContainerHigh,
                          fgColor: context.scheme.onSurface,
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionTitle(
                  title: 'Kişisel Bilgiler',
                  icon: Icons.badge_outlined,
                ),
                const SizedBox(height: 10),
                InfoRow(label: 'Cinsiyet', value: genderText(detail.gender)),
                if (detail.birthday != null)
                  InfoRow(
                    label: 'Doğum Tarihi',
                    value: formatDate(detail.birthday),
                  ),
                if (hasDeathday)
                  InfoRow(
                    label: 'Vefat Tarihi',
                    value: parsedDeath != null
                        ? formatDate(parsedDeath)
                        : deathText,
                  ),
                if (hasPlace) InfoRow(label: 'Doğum Yeri', value: place),
              ],
            ),
          ),
          if (externalEntries.isNotEmpty) ...[
            const SizedBox(height: 12),
            SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionTitle(
                    title: 'Dış Bağlantılar',
                    icon: Icons.share_outlined,
                  ),
                  const SizedBox(height: 10),
                  for (final item in externalEntries)
                    ExternalLinkTile(entry: item, onCopy: () {}),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Dış bağlantı kaydı (etiket + değer + ikon).
class ExternalEntry {
  const ExternalEntry({
    required this.label,
    required this.value,
    required this.icon,
  });
  final String label;
  final String value;
  final IconData icon;
}

/// Dış bağlantı satırı: ikon kutusu + etiket + değer.
class ExternalLinkTile extends StatelessWidget {
  const ExternalLinkTile({super.key, required this.entry, required this.onCopy});
  final ExternalEntry entry;
  final VoidCallback onCopy;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: context.scheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              entry.icon,
              size: 18,
              color: context.scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: context.scheme.onSurfaceVariant,
                  ),
                ),
                Text(
                  entry.value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}