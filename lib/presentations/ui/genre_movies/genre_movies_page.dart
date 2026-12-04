// lib/presentations/ui/genre_movies/genre_movies_page.dart
// Tür filmleri sayfası: film detayındaki bir türe basınca açılır.
// Sonsuz kaydırma ile (TMDB discover/movie?with_genres) o türün filmleri
// sayfa sayfa listelenir; karta basınca film detayı açılır.
// App bar'daki katman butonu "Açık Sayfalar" (recents) panelini açar.
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/theme_extensions.dart';
import '../../../app/utils/page_history_service.dart';
import '../../controllers/genre_movies_controller.dart';
import '../common/error_view.dart';
import '../common_titles/widgets/common_title_card.dart';
import '../movie_detail/movie_detail_helpers.dart';
import '../page_stack/page_stack_sheet.dart';

class GenreMoviesPage extends StatefulWidget {
  const GenreMoviesPage({super.key, this.genreId});

  final int? genreId;

  @override
  State<GenreMoviesPage> createState() => _GenreMoviesPageState();
}

class _GenreMoviesPageState extends State<GenreMoviesPage> {
  final ScrollController _scrollController = ScrollController();

  GenreMoviesController? _controller;

  /// App bar başlığı: route argümanından gelen tür adı (veri gelmeden de
  /// görünsün diye).
  String _genreName = 'Tür Filmleri';

  @override
  void initState() {
    super.initState();
    _readArguments();
    _scrollController.addListener(_onScroll);

    if (Get.isRegistered<GenreMoviesController>()) {
      _controller = Get.find<GenreMoviesController>();
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _readArguments() {
    final args = Get.arguments;
    if (args is Map) {
      final name = args['name'];
      if (name is String && name.trim().isNotEmpty) {
        _genreName = name.trim();
      }
    }
  }

  /// Liste sonuna ~600px kalınca bir sonraki sayfayı tetikler.
  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.maxScrollExtent - position.pixels < 600) {
      _controller?.loadNextPage();
    }
  }

  /// Bu sayfayı "Açık Sayfalar" paneline kaydeder: kart başlığı = tür adı,
  /// kart görseli = ilk filmin posteri.
  void _registerInHistory() {
    if (!Get.isRegistered<PageHistoryService>()) return;

    final firstPoster = _controller?.movies.isNotEmpty == true
        ? movieImageUrl(_controller!.movies.first.posterPath, size: 'w342')
        : null;

    Get.find<PageHistoryService>().upsertMeta(
      context,
      title: _genreName,
      subtitle: 'Tür Filmleri',
      imageUrl: firstPoster,
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller =
        _controller ??
        (Get.isRegistered<GenreMoviesController>()
            ? Get.find<GenreMoviesController>()
            : null);

    if (controller == null) {
      return Scaffold(
        backgroundColor: context.scheme.surface,
        appBar: AppBar(
          backgroundColor: context.scheme.surface,
          surfaceTintColor: Colors.transparent,
          title: Text(_genreName),
        ),
        body: const Center(
          child: Text('GenreMoviesController bulunamadı.'),
        ),
      );
    }

    return Scaffold(
      backgroundColor: context.scheme.surface,
      appBar: AppBar(
        backgroundColor: context.scheme.surface,
        surfaceTintColor: Colors.transparent,
        title: Text(
          _genreName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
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
    GenreMoviesController controller,
  ) {
    final requestedId = widget.genreId ?? 0;
    final mismatch =
        requestedId > 0 && controller.activeGenreId.value != requestedId;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (mismatch) {
        controller.startForGenre(requestedId);
        return;
      }
      if (controller.movies.isNotEmpty) _registerInHistory();
    });

    if (requestedId <= 0) {
      return const Center(child: Text('Geçersiz tür.'));
    }

    if (mismatch) {
      // Yükleniyor / hata / boş durumları, doğru tür verisi gelene kadar
      // startForGenre bitmeden ayrıştırılamaz; tek gösterge beklenir.
      return Center(
        child: CircularProgressIndicator(color: context.scheme.primary),
      );
    }

    if (controller.isLoading.value && controller.movies.isEmpty) {
      return Center(
        child: CircularProgressIndicator(color: context.scheme.primary),
      );
    }

    if (controller.errorMessage.value.isNotEmpty &&
        controller.movies.isEmpty) {
      return ErrorView(
        message: controller.errorMessage.value,
        icon: Icons.error_outline,
        onRetry: controller.retryStart,
      );
    }

    if (controller.movies.isEmpty) {
      return const Center(child: Text('Bu türde film bulunamadı.'));
    }

    final movies = controller.movies;

    return RefreshIndicator(
      color: context.scheme.primary,
      onRefresh: controller.refresh,
      child: ListView.separated(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(14),
        itemCount: movies.length + 1,
        separatorBuilder: (_, _) => const SizedBox(height: 4),
        itemBuilder: (context, index) {
          if (index >= movies.length) return _buildFooter(controller);

          final item = movies[index];
          return CommonTitleCard(item: item);
        },
      ),
    );
  }

  /// Liste sonu: sayfa yükleniyor / "bitti" bilgisi.
  Widget _buildFooter(GenreMoviesController controller) {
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
            'Tüm filmler gösterildi (${movieFormatInt(controller.movies.length)} film)',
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
