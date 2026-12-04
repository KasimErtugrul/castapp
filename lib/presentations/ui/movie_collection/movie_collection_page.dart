// lib/presentations/ui/movie_collection/movie_collection_page.dart
// Film serisi (koleksiyon) detay sayfası: üstte backdrop + poster + seri
// adı + açıklama, altta serideki filmler. Serideki bir filme basınca film
// detayı sayfası açılır. Kaynak film ("... filminden gelindin") vurgulanır.
// App bar'daki katman butonu "Açık Sayfalar" (recents) panelini açar.
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../app/theme/theme_extensions.dart';
import '../../../app/utils/page_history_service.dart';
import '../../../data/models/movie_collection_detail_model.dart';
import '../../controllers/movie_collection_controller.dart';
import '../common/error_view.dart';
import '../movie_detail/movie_detail_helpers.dart';
import '../page_stack/page_stack_sheet.dart';

class MovieCollectionPage extends StatefulWidget {
  const MovieCollectionPage({super.key, this.collectionId});

  final int? collectionId;

  @override
  State<MovieCollectionPage> createState() => _MovieCollectionPageState();
}

class _MovieCollectionPageState extends State<MovieCollectionPage> {
  MovieCollectionController? _controller;

  /// Bu sayfaya hangi filmden gelindiyse o filmin id'si (varsa kartta
  /// "BU FİLM" rozetiyle vurgulanır).
  int? _fromMovieId;

  /// Veri gelene kadar app bar'da gösterilecek yedek ad.
  String _fallbackName = 'Film Serisi';

  @override
  void initState() {
    super.initState();
    _readArguments();

    if (Get.isRegistered<MovieCollectionController>()) {
      _controller = Get.find<MovieCollectionController>();
      final id = widget.collectionId;
      if (id != null && id > 0) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _controller?.fetchCollectionDetails(id);
        });
      }
    }
  }

  void _readArguments() {
    final args = Get.arguments;
    if (args is Map) {
      final fromMovieId = args['fromMovieId'];
      if (fromMovieId is int) _fromMovieId = fromMovieId;

      final name = args['name'];
      if (name is String && name.trim().isNotEmpty) {
        _fallbackName = name.trim();
      }
    }
  }

  /// Serideki filme basınca film detayı sayfası açılır.
  void _openMovie(Part part) {
    final movieId = part.id;
    if (movieId == null || movieId <= 0) return;

    Get.toNamed(
      '${AppRoutes.movieDetail}?movieId=$movieId',
      arguments: <String, Object?>{
        'movieId': movieId,
        'title': part.title,
        'fromCollectionId': widget.collectionId,
      },
    );
  }

  /// Bu sayfayı "Açık Sayfalar" paneline kaydeder: kart başlığı = seri adı,
  /// kart görseli = koleksiyon backdrop'ı (yoksa poster).
  void _registerInHistory(MovieCollectionDetailModel collection) {
    if (!Get.isRegistered<PageHistoryService>()) return;

    final title = (collection.name?.trim().isNotEmpty == true)
        ? collection.name!.trim()
        : _fallbackName;
    final imageUrl = (collection.backdropPath?.trim().isNotEmpty == true)
        ? movieImageUrl(collection.backdropPath, size: 'w780')
        : movieImageUrl(collection.posterPath, size: 'w342');

    Get.find<PageHistoryService>().upsertMeta(
      context,
      title: title,
      subtitle: 'Film Serisi',
      imageUrl: imageUrl,
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller =
        _controller ??
        (Get.isRegistered<MovieCollectionController>()
            ? Get.find<MovieCollectionController>()
            : null);

    if (controller == null) {
      return Scaffold(
        backgroundColor: context.scheme.surface,
        appBar: AppBar(
          backgroundColor: context.scheme.surface,
          surfaceTintColor: Colors.transparent,
          title: const Text('Film Serisi'),
        ),
        body: const Center(
          child: Text('MovieCollectionController bulunamadı.'),
        ),
      );
    }

    return Scaffold(
      backgroundColor: context.scheme.surface,
      appBar: _buildAppBar(context, controller),
      body: Obx(() => _buildBody(context, controller)),
    );
  }

  PreferredSizeWidget _buildAppBar(
    BuildContext context,
    MovieCollectionController controller,
  ) {
    return AppBar(
      backgroundColor: context.scheme.surface,
      surfaceTintColor: Colors.transparent,
      title: Obx(() {
        final collection = controller.collection.value;
        final matches = collection?.id != null &&
            collection!.id == widget.collectionId;
        final title = (matches &&
                collection.name?.trim().isNotEmpty == true)
            ? collection.name!.trim()
            : _fallbackName;
        return Text(title, maxLines: 1, overflow: TextOverflow.ellipsis);
      }),
      actions: [
        IconButton(
          icon: const Icon(Icons.layers_outlined),
          tooltip: 'Açık sayfalar',
          onPressed: () => showOpenPagesSheet(context),
        ),
      ],
    );
  }

  Widget _buildBody(
    BuildContext context,
    MovieCollectionController controller,
  ) {
    final requestedId = widget.collectionId ?? 0;
    final collection = controller.collection.value;
    // Pop ile geri dönüldüğünde controller başka koleksiyonun verisini
    // tutuyor olabilir; id uyuşmuyorsa doğru koleksiyon yeniden çekilir.
    final mismatch = requestedId > 0 && collection?.id != requestedId;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (mismatch) {
        if (controller.errorMessage.value.isEmpty &&
            !controller.isLoading.value) {
          controller.fetchCollectionDetails(requestedId);
        }
        return;
      }
      if (collection != null) _registerInHistory(collection);
    });

    // Yüklüyor veya veri bekleniyor.
    if (mismatch || collection == null) {
      if (mismatch && controller.errorMessage.value.isNotEmpty) {
        return ErrorView(
          message: controller.errorMessage.value,
          icon: Icons.error_outline,
          onRetry: requestedId > 0
              ? () => controller.retryFetch(requestedId)
              : null,
        );
      }
      return Center(
        child: CircularProgressIndicator(color: context.scheme.primary),
      );
    }

    final parts = controller.sortedParts;
    final overview = collection.overview?.trim() ?? '';

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(context, collection, parts.length),
          const SizedBox(height: 20),
          if (overview.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'Konu',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: context.scheme.onSurface,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                overview,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.5,
                  color: context.scheme.onSurfaceVariant,
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Serideki Filmler (${parts.length})',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: context.scheme.onSurface,
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (parts.isEmpty)
            _buildEmptyBox(
              context,
              icon: Icons.local_movies_outlined,
              text: 'Bu seri için film bilgisi bulunamadı.',
            )
          else
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  for (var i = 0; i < parts.length; i++) ...[
                    _buildPartCard(context, parts[i], i + 1),
                    if (i < parts.length - 1) const SizedBox(height: 12),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Üst başlık: backdrop + poster + seri adı + film sayısı
  // ---------------------------------------------------------------------------

  Widget _buildHeader(
    BuildContext context,
    MovieCollectionDetailModel collection,
    int partCount,
  ) {
    final backdrop = movieImageUrl(collection.backdropPath, size: 'w780');
    final poster = movieImageUrl(collection.posterPath, size: 'w185');
    final name = (collection.name?.trim().isNotEmpty == true)
        ? collection.name!.trim()
        : _fallbackName;

    return SizedBox(
      height: 200,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (backdrop != null)
            Image.network(
              backdrop,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Container(color: movieImageScrim),
            )
          else
            Container(color: movieImageScrim),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  movieImageScrim.withValues(alpha: 0.25),
                  movieImageScrim.withValues(alpha: 0.55),
                  movieImageScrim.withValues(alpha: 0.92),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (poster != null) ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      poster,
                      width: 64,
                      height: 96,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const SizedBox.shrink(),
                    ),
                  ),
                  const SizedBox(width: 14),
                ],
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'FİLM SERİSİ',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.4,
                            color: movieOnImage,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          height: 1.15,
                          color: movieOnImage,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '$partCount film',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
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
    );
  }

  // ---------------------------------------------------------------------------
  // Serideki film kartları
  // ---------------------------------------------------------------------------

  Widget _buildPartCard(BuildContext context, Part part, int order) {
    final poster = movieImageUrl(part.posterPath, size: 'w185');
    final title = (part.title?.trim().isNotEmpty == true)
        ? part.title!.trim()
        : (part.originalTitle?.trim().isNotEmpty == true)
            ? part.originalTitle!.trim()
            : 'Başlıksız Yapım';
    final year = part.releaseDate?.year.toString();
    final overview = part.overview?.trim() ?? '';
    final vote = part.voteAverage;
    final isCurrentMovie =
        _fromMovieId != null && part.id != null && part.id == _fromMovieId;

    return Container(
      decoration: BoxDecoration(
        color: context.scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isCurrentMovie
              ? context.scheme.primary.withValues(alpha: 0.9)
              : context.scheme.outlineVariant.withValues(alpha: 0.40),
          width: isCurrentMovie ? 1.5 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: part.id != null ? () => _openMovie(part) : null,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Sıra numarası rozeti
                SizedBox(
                  width: 24,
                  child: Column(
                    children: [
                      Container(
                        width: 24,
                        height: 24,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: isCurrentMovie
                              ? context.scheme.primary
                              : context.scheme.surfaceContainerHigh,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '$order',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: isCurrentMovie
                                ? context.scheme.onPrimary
                                : context.scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: SizedBox(
                    width: 62,
                    height: 92,
                    child: (poster != null)
                        ? Image.network(
                            poster,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => Container(
                              color: context.scheme.surfaceContainerHigh,
                              child: Icon(
                                Icons.movie_outlined,
                                color: context.scheme.outline,
                              ),
                            ),
                          )
                        : Container(
                            color: context.scheme.surfaceContainerHigh,
                            child: Icon(
                              Icons.movie_outlined,
                              color: context.scheme.outline,
                            ),
                          ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          if (isCurrentMovie) ...[
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: context.scheme.primary,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                'BU FİLM',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: context.scheme.onPrimary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                          ],
                          if (year != null) ...[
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
                          if ((vote ?? 0) > 0) ...[
                            Icon(
                              Icons.star_rounded,
                              size: 16,
                              color: context.appColors.star,
                            ),
                            const SizedBox(width: 2),
                            Text(
                              vote!.toStringAsFixed(1),
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 5),
                      Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (overview.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          overview,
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
                const SizedBox(width: 4),
                Icon(
                  Icons.chevron_right,
                  size: 20,
                  color: context.scheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyBox(
    BuildContext context, {
    required IconData icon,
    required String text,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: context.scheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Icon(icon, size: 22, color: context.scheme.onSurfaceVariant),
            const SizedBox(height: 6),
            Text(
              text,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: context.scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
