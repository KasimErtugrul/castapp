// lib/presentations/ui/common_titles/common_titles_page.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../data/models/common_title_model.dart';
import '../../../data/models/person_search_model.dart';
import '../../controllers/common_titles_controller.dart';
import '../../../app/theme/theme_extensions.dart';

const String _tmdbImageBase = 'https://image.tmdb.org/t/p';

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
        final selected = _controller.selectedPeople;
        final query = _controller.searchQuery.value;
        final searchResults = _controller.searchResults;
        final isSearching = _controller.isSearchingPeople.value;
        final searchErr = _controller.searchError.value;
        final isLoading = _controller.isLoading.value;
        final error = _controller.errorMessage.value;
        final hasSearched = _controller.hasSearched.value;
        final results = _controller.titles;

        return ListView(
          padding: const EdgeInsets.all(14),
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: context.scheme.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: context.scheme.outlineVariant),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text(
                        'Kişi Ara ve Seç',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '${selected.length} / ${CommonTitlesController.maxPeople} (Min. ${CommonTitlesController.minPeople})',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: _controller.canSearch
                              ? context.appColors.successFg
                              : context.scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _searchController,
                    onChanged: _controller.updateSearchQuery,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText:
                          'İsim yazın (ör. Cem Yılmaz, Haluk Bilginer...)',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: query.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.close),
                              onPressed: () {
                                _searchController.clear();
                                _controller.clearSearch();
                              },
                            )
                          : null,
                      isDense: true,
                      border: const OutlineInputBorder(),
                    ),
                  ),

                  // Arama Sonuç Alanı
                  if (query.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    if (query.length < CommonTitlesController.minQueryLength)
                      Text(
                        'Arama için en az ${CommonTitlesController.minQueryLength} karakter yazın.',
                        style: TextStyle(
                          fontSize: 12,
                          color: context.scheme.onSurfaceVariant,
                        ),
                      )
                    else if (isSearching)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 14),
                        child: Center(
                          child: SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2.2),
                          ),
                        ),
                      )
                    else if (searchErr.isNotEmpty)
                      Text(
                        searchErr,
                        style: TextStyle(
                          fontSize: 13,
                          color: context.scheme.error,
                        ),
                      )
                    else if (searchResults.isEmpty)
                      Text(
                        '"$query" için eşleşen kişi bulunamadı.',
                        style: TextStyle(
                          fontSize: 13,
                          color: context.scheme.onSurfaceVariant,
                        ),
                      )
                    else
                      Material(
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
                              final checked = _controller.isSelected(person.id);
                              return ListTile(
                                dense: true,
                                leading: _PersonAvatar(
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
                                  checked
                                      ? Icons.check_circle
                                      : Icons.add_circle_outline,
                                  color: checked
                                      ? Theme.of(context).colorScheme.primary
                                      : context.scheme.onSurfaceVariant,
                                ),
                                onTap: () => _onSelectPerson(person),
                              );
                            },
                          ),
                        ),
                      ),
                  ],

                  // Seçili Kişiler
                  const SizedBox(height: 12),
                  const Text(
                    'Seçili Kişiler',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 6),
                  if (selected.isEmpty)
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
                        for (final person in selected)
                          Chip(
                            avatar: _PersonAvatar(
                              path: person.profilePath,
                              name: person.name,
                              radius: 12,
                            ),
                            label: Text(person.name),
                            onDeleted: () =>
                                _controller.removePerson(person.id),
                          ),
                      ],
                    ),
                ],
              ),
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
              for (final item in results) _CommonTitleCard(item: item),
            ],
          ],
        );
      }),
    );
  }
}

class _PersonAvatar extends StatelessWidget {
  const _PersonAvatar({
    required this.path,
    required this.name,
    this.radius = 18,
  });

  final String? path;
  final String name;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final initial = name.trim().isNotEmpty
        ? name.trim().characters.first.toUpperCase()
        : '?';
    final raw = path?.trim();

    if (raw == null || raw.isEmpty) {
      return CircleAvatar(
        radius: radius,
        backgroundColor: context.scheme.surfaceContainerHighest,
        child: Text(
          initial,
          style: TextStyle(
            fontSize: radius * 0.8,
            fontWeight: FontWeight.bold,
            color: context.scheme.onSurface,
          ),
        ),
      );
    }

    final formatted = raw.startsWith('/') ? raw : '/$raw';
    return CircleAvatar(
      radius: radius,
      backgroundColor: context.scheme.surfaceContainerHigh,
      backgroundImage: NetworkImage('$_tmdbImageBase/w185$formatted'),
    );
  }
}

class _CommonTitleCard extends StatelessWidget {
  const _CommonTitleCard({required this.item});

  final CommonTitleModel item;

  String get _displayTitle {
    if (item.title.trim().isNotEmpty) return item.title.trim();
    if (item.originalTitle != null && item.originalTitle!.trim().isNotEmpty) {
      return item.originalTitle!.trim();
    }
    return 'Başlıksız Yapım';
  }

  void _openMovieDetail() {
    if (!item.isMovie) return;
    Get.toNamed(
      '${AppRoutes.movieDetail}?movieId=${item.titleId}',
      arguments: {
        'movieId': item.titleId,
        'mediaType': item.mediaType,
        'title': _displayTitle,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final poster = item.posterPath ?? item.backdropPath;
    final year = item.releaseDate?.year.toString();
    final isMovie = item.isMovie;

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      color: isMovie ? context.appColors.movieSurface : context.appColors.seriesSurface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: isMovie ? context.appColors.movieBorder : context.appColors.seriesBorder,
        ),
      ),
      child: InkWell(
        onTap: isMovie ? _openMovieDetail : null,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(
                  width: 66,
                  height: 98,
                  child: _PosterThumb(path: poster),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: isMovie
                                ? context.appColors.movieBadgeBg
                                : context.appColors.seriesBadgeBg,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            isMovie ? 'FİLM' : 'DİZİ',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: isMovie
                                  ? context.appColors.movieBadgeFg
                                  : context.appColors.seriesBadgeFg,
                            ),
                          ),
                        ),
                        if (year != null) ...[
                          const SizedBox(width: 8),
                          Text(
                            year,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: context.scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                        const Spacer(),
                        if ((item.voteAverage ?? 0) > 0) ...[
                          Icon(
                            Icons.star_rounded,
                            size: 16,
                            color: context.appColors.star,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            item.voteAverage!.toStringAsFixed(1),
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _displayTitle,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (item.originalTitle != null &&
                        item.originalTitle!.trim().isNotEmpty &&
                        item.originalTitle!.trim() != _displayTitle)
                      Text(
                        item.originalTitle!.trim(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: context.scheme.onSurfaceVariant,
                        ),
                      ),
                    if (item.overview != null &&
                        item.overview!.trim().isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        item.overview!.trim(),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.35,
                          color: context.scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                    if (item.people.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          for (final person in item.people)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: context.scheme.onSurface.withValues(alpha: 0.05),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                person.name,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PosterThumb extends StatelessWidget {
  const _PosterThumb({required this.path});

  final String? path;

  @override
  Widget build(BuildContext context) {
    final placeholder = Container(
      color: context.scheme.surfaceContainerHigh,
      alignment: Alignment.center,
      child: Icon(Icons.movie_outlined, color: context.scheme.outline),
    );

    final raw = path?.trim();
    if (raw == null || raw.isEmpty) return placeholder;

    final formatted = raw.startsWith('/') ? raw : '/$raw';
    return Image.network(
      '$_tmdbImageBase/w185$formatted',
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => placeholder,
    );
  }
}
