// lib/presentations/ui/movie_detail/widgets/tags_links_section.dart
// "Etiketler ve Bağlantılar" bölümü: anahtar kelimeler + resmi site + dış bağlantılar.
import 'package:flutter/material.dart';

import '../../../../app/theme/theme_extensions.dart';
import '../../../../data/models/movie_detail_model.dart';

class MovieTagsLinksSection extends StatelessWidget {
  const MovieTagsLinksSection({
    super.key,
    required this.keywords,
    required this.homepage,
    required this.externalIds,
    required this.onOpenExternalUrl,
  });

  final List<Genre> keywords;
  final String? homepage;
  final ExternalIds? externalIds;
  final void Function(String url, String label)? onOpenExternalUrl;

  @override
  Widget build(BuildContext context) {
    final ext = externalIds;
    final hasHomepage = homepage != null && homepage!.trim().isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Etiketler ve Bağlantılar',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: context.scheme.onSurface,
          ),
        ),
        if (keywords.isNotEmpty) ...[
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: keywords.map((kw) {
              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: context.scheme.surfaceContainer,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  kw.name ?? '—',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: context.scheme.onSurfaceVariant,
                  ),
                ),
              );
            }).toList(),
          ),
        ],
        if (hasHomepage) ...[
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: context.scheme.primary,
                foregroundColor: context.scheme.onPrimary,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: const StadiumBorder(),
              ),
              onPressed: onOpenExternalUrl == null
                  ? null
                  : () => onOpenExternalUrl!(
                      homepage!.trim(),
                      'Resmi Web Sitesi',
                    ),
              icon: const Icon(Icons.language, size: 18),
              label: const Text(
                'Resmi Web Sitesini Ziyaret Et',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
        if (ext != null) ...[
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _externalCard(
                  context,
                  title: 'IMDb',
                  value: ext.imdbId,
                  url: ext.imdbId != null && ext.imdbId!.trim().isNotEmpty
                      ? 'https://www.imdb.com/title/${ext.imdbId!.trim()}'
                      : null,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _externalCard(
                  context,
                  title: 'Wikidata',
                  value: ext.wikidataId,
                  url:
                      ext.wikidataId != null &&
                          ext.wikidataId!.trim().isNotEmpty
                      ? 'https://www.wikidata.org/wiki/${ext.wikidataId!.trim()}'
                      : null,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _socialCard(context, label: 'Facebook', value: ext.facebookId),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _socialCard(context, label: 'Instagram', value: ext.instagramId),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _socialCard(context, label: 'X / Twitter', value: ext.twitterId),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _externalCard(BuildContext context, {
    required String title,
    required String? value,
    required String? url,
  }) {
    final hasVal = value != null && value.trim().isNotEmpty;
    final canOpen = hasVal && url != null && onOpenExternalUrl != null;

    return Material(
      color: context.scheme.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: canOpen ? () => onOpenExternalUrl!(url, title) : null,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: context.scheme.outlineVariant.withValues(alpha: 0.40)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: context.scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      hasVal ? value.trim() : '—',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 12,
                        color: context.scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (canOpen)
                Icon(Icons.open_in_new, size: 18, color: context.scheme.primary),
            ],
          ),
        ),
      ),
    );
  }

  Widget _socialCard(BuildContext context, {required String label, required String? value}) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: context.scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: context.scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            (value != null && value.trim().isNotEmpty) ? value.trim() : '—',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12, color: context.scheme.onSurface),
          ),
        ],
      ),
    );
  }
}
