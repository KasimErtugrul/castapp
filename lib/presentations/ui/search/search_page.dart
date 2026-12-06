// lib/presentations/ui/search/search_page.dart
// Ara sekmesi: TMDB /search/multi ile film + dizi + kişi karışık arama.
// Yazarken otomatik (500ms debounce), gönderince hemen; sonsuz kaydırma;
// Tümü / Film / Dizi / Kişi filtreleri; son aramalar çubuğu.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../app/settings/settings_service.dart';
import '../../../app/theme/theme_extensions.dart';
import '../../controllers/multi_search_controller.dart';
import '../../../data/models/multi_search_model.dart';
import '../common/error_view.dart';
import '../common/tmdb_image.dart';
import '../common_titles/widgets/common_title_card.dart';
import '../movie_detail/movie_detail_helpers.dart';
import '../page_stack/page_stack_sheet.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController _textController = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  MultiSearchController? _controller;

  @override
  void initState() {
    super.initState();
    if (Get.isRegistered<MultiSearchController>()) {
      _controller = Get.find<MultiSearchController>();
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    if (controller == null) {
      return Scaffold(
        backgroundColor: context.scheme.surface,
        appBar: AppBar(
          backgroundColor: context.scheme.surface,
          surfaceTintColor: Colors.transparent,
          title: const Text('Ara'),
        ),
        body: const Center(
          child: Text('MultiSearchController bulunamadı.'),
        ),
      );
    }

    return Scaffold(
      backgroundColor: context.scheme.surface,
      appBar: AppBar(
        backgroundColor: context.scheme.surface,
        surfaceTintColor: Colors.transparent,
        title: const Text('Ara'),
        actions: [
          IconButton(
            icon: const Icon(Icons.layers_outlined),
            tooltip: 'Açık sayfalar',
            onPressed: () => showOpenPagesSheet(context),
          ),
        ],
      ),
      body: Obx(() => _buildBody(context, controller)),
    );
  }

  Widget _buildBody(
    BuildContext context,
    MultiSearchController controller,
  ) {
    return Column(
      children: [
        _buildSearchField(context, controller),
        if (controller.hasSearched.value &&
            controller.results.isNotEmpty)
          _buildFilterChips(context, controller),
        Expanded(child: _buildContent(context, controller)),
      ],
    );
  }

  Widget _buildSearchField(
    BuildContext context,
    MultiSearchController controller,
  ) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 6, 14, 6),
      child: TextField(
        controller: _textController,
        focusNode: _focusNode,
        textInputAction: TextInputAction.search,
        keyboardType: TextInputType.text,
        onChanged: controller.onQueryChanged,
        onSubmitted: controller.submitQuery,
        decoration: InputDecoration(
          hintText: 'Film, dizi veya kişi ara...',
          prefixIcon: const Icon(Icons.search),
          isDense: true,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          suffixIcon: Obx(() {
            if (controller.query.value.isEmpty) {
              return const SizedBox.shrink();
            }
            return IconButton(
              tooltip: 'Temizle',
              icon: const Icon(Icons.close, size: 20),
              onPressed: () {
                _textController.clear();
                controller.clearQuery();
                _focusNode.requestFocus();
              },
            );
          }),
        ),
      ),
    );
  }

  Widget _buildFilterChips(
    BuildContext context,
    MultiSearchController controller,
  ) {
    const options = [
      ('all', 'Tümü', Icons.public),
      ('movie', 'Film', Icons.movie_outlined),
      ('tv', 'Dizi', Icons.tv_outlined),
      ('person', 'Kişi', Icons.person_outline),
    ];

    return SizedBox(
      height: 42,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        scrollDirection: Axis.horizontal,
        itemCount: options.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final (value, label, icon) = options[index];
          final selected = controller.filter.value == value;
          return FilterChip(
            selected: selected,
            showCheckmark: false,
            label: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 16),
                const SizedBox(width: 5),
                Text(label),
              ],
            ),
            onSelected: (_) {
              if (SettingsService.tryGet()?.hapticFeedback.value ?? true) {
                HapticFeedback.selectionClick();
              }
              controller.setFilter(value);
            },
          );
        },
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    MultiSearchController controller,
  ) {
    // Henüz arama yapılmadı: son aramalar + boş durum ipuçları.
    if (!controller.hasSearched.value &&
        controller.query.value.isEmpty) {
      return _buildIdleState(context, controller);
    }

    if (controller.isLoading.value && controller.results.isEmpty) {
      return Center(
        child: CircularProgressIndicator(color: context.scheme.primary),
      );
    }

    if (controller.errorMessage.value.isNotEmpty &&
        controller.results.isEmpty) {
      return ErrorView(
        message: controller.errorMessage.value,
        icon: Icons.search_off,
        onRetry: controller.retrySearch,
      );
    }

    final items = controller.filteredResults;

    if (items.isEmpty) {
      return Center(
        child: Text(
          controller.results.isEmpty
              ? 'Sonuç bulunamadı.'
              : 'Bu türde sonuç bulunamadı.',
          style: TextStyle(color: context.scheme.onSurfaceVariant),
        ),
      );
    }

    return RefreshIndicator(
      color: context.scheme.primary,
      onRefresh: () => controller.search(controller.query.value),
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(14, 8, 14, 16),
        itemCount: items.length + 1,
        separatorBuilder: (_, _) => const SizedBox(height: 4),
        itemBuilder: (context, index) {
          if (index >= items.length) {
            return _buildFooter(context, controller);
          }
          final item = items[index];
          return item.isPerson
              ? SearchPersonTile(item: item)
              : SearchTitleTile(item: item);
        },
      ),
    );
  }

  Widget _buildIdleState(
    BuildContext context,
    MultiSearchController controller,
  ) {
    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        const SizedBox(height: 12),
        Icon(
          Icons.manage_search,
          size: 56,
          color: context.scheme.onSurfaceVariant.withValues(alpha: 0.5),
        ),
        const SizedBox(height: 12),
        Center(
          child: Text(
            'Film, dizi ve kişileri tek arama kutusunda bul.',
            style: TextStyle(
              fontSize: 14,
              color: context.scheme.onSurfaceVariant,
            ),
          ),
        ),
        Obx(() {
          if (controller.recentSearches.isEmpty) {
            return const SizedBox.shrink();
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 24),
              Row(
                children: [
                  const Text(
                    'Son aramalar',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: controller.clearRecentSearches,
                    child: const Text('Temizle'),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final recent in controller.recentSearches)
                    ActionChip(
                      label: Text(recent),
                      onPressed: () {
                        _textController.text = recent;
                        _focusNode.requestFocus();
                        controller.searchFromRecent(recent);
                      },
                    ),
                ],
              ),
            ],
          );
        }),
      ],
    );
  }

  /// Liste sonu: sayfa yükleniyor / "bitti" bilgisi.
  Widget _buildFooter(
    BuildContext context,
    MultiSearchController controller,
  ) {
    if (controller.isLoadingMore.value) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 18),
        child: Center(child: CircularProgressIndicator(strokeWidth: 2.2)),
      );
    }

    if (!controller.hasMore.value) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 18),
        child: Center(
          child: Text(
            'Tüm sonuçlar gösterildi '
            '(${movieFormatInt(controller.results.length)} sonuç)',
            style: TextStyle(
              fontSize: 12,
              color: context.scheme.onSurfaceVariant,
            ),
          ),
        ),
      );
    }

    // Sonraki sayfayı tetiklemek için kullanıcı biraz daha kaydırsın.
    return const SizedBox(height: 24);
  }
}

/// Ortak rozet stili: FİLM / DİZİ / KİŞİ.
class _Badge extends StatelessWidget {
  const _Badge(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: context.scheme.onSurface.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

/// Film / dizi sonuç kartı. Karta basınca ilgili detay sayfası açılır.
class SearchTitleTile extends StatelessWidget {
  const SearchTitleTile({super.key, required this.item});

  final MultiSearchResult item;

  void _openDetail() {
    if (item.isTv) {
      Get.toNamed(
        '${AppRoutes.tvSeriesDetail}?seriesId=${item.id}',
        arguments: {
          'seriesId': item.id,
          'mediaType': 'tv',
          'title': item.title,
        },
      );
      return;
    }
    Get.toNamed(
      '${AppRoutes.movieDetail}?movieId=${item.id}',
      arguments: {
        'movieId': item.id,
        'mediaType': 'movie',
        'title': item.title,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final year = item.releaseDate?.year.toString();
    final isTv = item.isTv;

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      color: isTv
          ? context.appColors.seriesSurface
          : context.appColors.movieSurface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: isTv
              ? context.appColors.seriesBorder
              : context.appColors.movieBorder,
        ),
      ),
      child: InkWell(
        onTap: _openDetail,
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
                  child: PosterThumb(path: item.displayImagePath),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        _Badge(isTv ? 'DİZİ' : 'FİLM'),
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
                      item.title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (item.originalTitle != null &&
                        item.originalTitle!.trim().isNotEmpty &&
                        item.originalTitle!.trim() != item.title)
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

/// Kişi sonuç kartı: profil fotoğrafı + ad + tanınmış yapımlar.
class SearchPersonTile extends StatelessWidget {
  const SearchPersonTile({super.key, required this.item});

  final MultiSearchResult item;

  void _openDetail() {
    Get.toNamed(
      '${AppRoutes.personDetail}?personId=${item.id}',
      arguments: {'personId': item.id, 'title': item.title},
    );
  }

  @override
  Widget build(BuildContext context) {
    final knownForNames = item.knownFor
        .where((t) => t.title.trim().isNotEmpty)
        .take(3)
        .map((t) => t.title.trim())
        .toList();

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      color: context.scheme.surfaceContainerHigh,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: context.scheme.outlineVariant),
      ),
      child: InkWell(
        onTap: _openDetail,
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
                  child: PersonSearchThumb(path: item.profilePath),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        _Badge('KİŞİ'),
                        if ((item.popularity ?? 0) > 0) ...[
                          const SizedBox(width: 8),
                          Icon(
                            Icons.trending_up,
                            size: 14,
                            color: context.scheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            item.popularity!.toStringAsFixed(0),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: context.scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item.title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (knownForNames.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        'Tanınıyor: ${knownForNames.join(', ')}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12.5,
                          color: context.scheme.onSurfaceVariant,
                        ),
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

/// Kişi profil görseli; yolu yoksa kişi ikonu gösterir.
class PersonSearchThumb extends StatelessWidget {
  const PersonSearchThumb({super.key, required this.path});

  final String? path;

  @override
  Widget build(BuildContext context) {
    final placeholder = Container(
      color: context.scheme.surfaceContainerHigh,
      alignment: Alignment.center,
      child: Icon(Icons.person, color: context.scheme.outline),
    );

    final raw = path?.trim();
    if (raw == null || raw.isEmpty) return placeholder;

    final formatted = raw.startsWith('/') ? raw : '/$raw';
    return Image.network(
      '$tmdbImageBase/w185$formatted',
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => placeholder,
    );
  }
}
