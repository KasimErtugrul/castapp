// lib/presentations/ui/movie_detail/widgets/collection_section.dart
// "Seri" bölümü: film serisi koleksiyon kartı (backdrop + poster + "Seriyi Gör").
import 'package:flutter/material.dart';

import '../../../../app/theme/theme_extensions.dart';
import '../../../../data/models/movie_detail_model.dart';
import '../movie_detail_helpers.dart';

class MovieCollectionSection extends StatelessWidget {
  const MovieCollectionSection({
    super.key,
    required this.collection,
    this.onExploreCollection,
  });

  final BelongsToCollection? collection;
  final void Function(int collectionId, String? collectionName)?
  onExploreCollection;

  @override
  Widget build(BuildContext context) {
    if (collection == null) return const SizedBox.shrink();

    final colBackdrop = movieImageUrl(collection!.backdropPath, size: 'w780');
    final colPoster = movieImageUrl(collection!.posterPath, size: 'w185');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Seri',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: context.scheme.onSurface,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            color: context.scheme.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: context.scheme.outlineVariant.withValues(alpha: 0.40)),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              SizedBox(
                height: 128,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (colBackdrop != null)
                      Image.network(
                        colBackdrop,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) =>
                            Container(color: movieImageScrim),
                      )
                    else
                      Container(color: movieImageScrim),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            movieImageScrim.withValues(alpha: 0.20),
                            movieImageScrim.withValues(alpha: 0.60),
                            movieImageScrim.withValues(alpha: 0.95),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          if (colPoster != null) ...[
                            ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: Image.network(
                                colPoster,
                                width: 48,
                                height: 72,
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) =>
                                    const SizedBox.shrink(),
                              ),
                            ),
                            const SizedBox(width: 12),
                          ],
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Film Serisi',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                    color: movieOnImage,
                                  ),
                                ),
                                Text(
                                  collection!.name ?? 'Seri',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                    color: movieOnImage,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      collection!.id != null
                          ? 'Koleksiyon #${collection!.id}'
                          : 'Seri koleksiyonu',
                      style: TextStyle(
                        fontSize: 12,
                        color: context.scheme.onSurfaceVariant,
                      ),
                    ),
                    if (onExploreCollection != null && collection!.id != null)
                      FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: context.scheme.primary,
                          foregroundColor: context.scheme.onPrimary,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          shape: const StadiumBorder(),
                        ),
                        onPressed: () => onExploreCollection!(
                          collection!.id!,
                          collection!.name,
                        ),
                        child: const Text(
                          'Seriyi Gör',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
