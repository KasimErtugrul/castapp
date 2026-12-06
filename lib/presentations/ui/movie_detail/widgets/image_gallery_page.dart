// lib/presentations/ui/movie_detail/widgets/image_gallery_page.dart
// Tam ekran resim galerisi: üstte büyük görsel (sayfa kaydırmalı + zoom),
// altta seçili kareyi merkeze alan küçük resim şeridi.
// Kaynak kartlardaki Hero(tag: 'media-<file_path>') ile açılış animasyonu
// yapar (MediaSection içinde açılır).
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/theme/theme_extensions.dart';
import '../../../../app/utils/page_history_service.dart';
import '../../../../app/settings/settings_service.dart';
import '../../../../data/models/movie_detail_model.dart';
import '../movie_detail_helpers.dart';

class ImageGalleryPage extends StatefulWidget {
  const ImageGalleryPage({
    super.key,
    required this.items,
    required this.initialIndex,
    this.title,
  });

  final List<Backdrop> items;
  final int initialIndex;
  final String? title;

  /// Kaynak kartın Hero animasyonuyla tam ekran galeriyi açar.
  static Future<void> push(
    BuildContext context, {
    required List<Backdrop> items,
    required int initialIndex,
    String? title,
  }) {
    return Navigator.of(context).push(
      MaterialPageRoute(
        fullscreenDialog: true,
        // Route adı: "Açık Sayfalar" (recents) panelinde 'Resim Galerisi'
        // olarak etiketlenmesi için gerekli.
        settings: const RouteSettings(name: '/imageGallery'),
        builder: (_) => ImageGalleryPage(
          items: items,
          initialIndex: initialIndex,
          title: title,
        ),
      ),
    );
  }

  @override
  State<ImageGalleryPage> createState() => _ImageGalleryPageState();
}

class _ImageGalleryPageState extends State<ImageGalleryPage>
    with TickerProviderStateMixin {
  static const double _thumbWidth = 96;
  static const double _thumbGap = 8;
  static const double _thumbHeight = 72;

  late int _index = widget.initialIndex.clamp(0, widget.items.length - 1);
  late final PageController _pageController = PageController(
    initialPage: _index,
  );
  final ScrollController _thumbController = ScrollController();
  // Zoom durumu: zoom açıkken PageView kaydırma devre dışı kalır; böylece
  // görselin ayrıntılarına bakarken sayfa yanlışlıkla değişmez.
  final TransformationController _transformCtrl = TransformationController();
  bool _zoomed = false;
  AnimationController? _zoomAnim;

  @override
  void initState() {
    super.initState();
    _transformCtrl.addListener(_onTransformChanged);

    // "Açık Sayfalar" (recents) paneline kendi görseliyle kaydol.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !Get.isRegistered<PageHistoryService>()) return;
      final current = widget.items[_index.clamp(0, widget.items.length - 1)];
      Get.find<PageHistoryService>().upsertMeta(
        context,
        title: widget.title ?? 'Resim Galerisi',
        subtitle: 'Resim Galerisi',
        imageUrl: movieImageUrl(current.filePath, size: 'w342'),
      );
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    _thumbController.dispose();
    _zoomAnim?.dispose();
    _transformCtrl.dispose();
    super.dispose();
  }

  void _onTransformChanged() {
    final zoomedNow = _transformCtrl.value.getMaxScaleOnAxis() > 1.01;
    if (zoomedNow != _zoomed) setState(() => _zoomed = zoomedNow);
  }

  void _onPageChanged(int newIndex) {
    setState(() => _index = newIndex);
    _centerThumb(newIndex);
    // Sayfa değişince zoom'u sıfırla.
    _zoomAnim?.dispose();
    _zoomAnim = null;
    _transformCtrl.value = Matrix4.identity();
  }

  void _selectThumb(int newIndex) {
    _pageController.animateToPage(
      newIndex,
      duration: appMotion(300),
      curve: Curves.easeOut,
    );
  }

  /// Seçili küçük resmi şeridin ortasına getirir.
  void _centerThumb(int newIndex) {
    if (!_thumbController.hasClients) return;
    final viewport = _thumbController.position.viewportDimension;
    final target =
        newIndex * (_thumbWidth + _thumbGap) + _thumbWidth / 2 - viewport / 2;
    _thumbController.animateTo(
      target.clamp(0.0, _thumbController.position.maxScrollExtent),
      duration: appMotion(250),
      curve: Curves.easeOut,
    );
  }

  /// Çift dokunuş: zoom yoksa dokunulan yere 2.5x yakınlaştır, varsa sıfırla.
  void _handleDoubleTap(TapDownDetails details) {
    if (_zoomed) {
      _animateTransformationTo(Matrix4.identity());
      return;
    }
    const scale = 2.5;
    final pos = details.localPosition;
    _animateTransformationTo(
      Matrix4(
        scale, 0, 0, 0, //
        0, scale, 0, 0,
        0, 0, 1, 0,
        -pos.dx * (scale - 1), -pos.dy * (scale - 1), 0, 1,
      ),
    );
  }

  void _animateTransformationTo(Matrix4 target) {
    _zoomAnim?.dispose();
    final anim = AnimationController(
      vsync: this,
      duration: appMotion(200),
    );
    _zoomAnim = anim;
    final tween = Matrix4Tween(
      begin: _transformCtrl.value,
      end: target,
    ).animate(CurvedAnimation(parent: anim, curve: Curves.easeOut));
    void listener() {
      _transformCtrl.value = tween.value;
      if (!anim.isAnimating) {
        anim.removeListener(listener);
        anim.dispose();
        if (identical(_zoomAnim, anim)) _zoomAnim = null;
      }
    }

    anim.addListener(listener);
    anim.forward();
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.items;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Column(
        children: [
          _buildTopBar(context, items),
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              // Zoom açıkken sayfa kaydırma kapalı; görseli gezerken
              // yatay sürükleme resmi pan'lar, sayfa değiştirmez.
              physics: _zoomed
                  ? const NeverScrollableScrollPhysics()
                  : const PageScrollPhysics(),
              itemCount: items.length,
              onPageChanged: _onPageChanged,
              itemBuilder: (context, index) {
                final img = items[index];
                final url = movieImageUrl(img.filePath, size: 'w1280');

                return GestureDetector(
                  onDoubleTapDown: _handleDoubleTap,
                  onDoubleTap: () {}, // onDoubleTapDown tetiklensin diye gerekli
                  child: InteractiveViewer(
                    transformationController: _transformCtrl,
                    // Zoom kapalıyken tek parmak sürükleme PageView'a gitsin.
                    panEnabled: _zoomed,
                    minScale: 1,
                    maxScale: 4,
                    child: Center(
                      child: Hero(
                        tag: 'media-${img.filePath}',
                        child: (url != null)
                            ? Image.network(
                                url,
                                fit: BoxFit.contain,
                                errorBuilder: (_, _, _) => const Icon(
                                  Icons.broken_image,
                                  color: Colors.white38,
                                  size: 48,
                                ),
                              )
                            : const Icon(
                                Icons.image_not_supported,
                                color: Colors.white38,
                                size: 48,
                              ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          _buildThumbnailBar(context, items),
        ],
      ),
    );
  }

  Widget _buildTopBar(BuildContext context, List<Backdrop> items) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 16, 4),
        child: Row(
          children: [
            _GalleryIconButton(
              icon: Icons.close,
              onTap: () => Navigator.of(context).maybePop(),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                widget.title ?? '',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Colors.white70,
                ),
              ),
            ),
            Text(
              '${_index + 1} / ${items.length}',
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 13,
                color: Colors.white70,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildThumbnailBar(BuildContext context, List<Backdrop> items) {
    return Container(
      color: Colors.black,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 6, 12, 8),
          child: SizedBox(
            height: _thumbHeight,
            child: ListView.separated(
              controller: _thumbController,
              scrollDirection: Axis.horizontal,
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(width: _thumbGap),
              itemBuilder: (context, index) {
                final img = items[index];
                final selected = index == _index;
                final url = movieImageUrl(img.filePath, size: 'w154');

                return GestureDetector(
                  onTap: () => _selectThumb(index),
                  child: Container(
                    width: _thumbWidth,
                    height: _thumbHeight,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: selected
                            ? context.scheme.primary
                            : Colors.white24,
                        width: selected ? 2 : 1,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: (url != null)
                        ? Image.network(
                            url,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => Container(
                              color: Colors.white10,
                            ),
                          )
                        : Container(color: Colors.white10),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// Galeri üst barındaki yuvarlak ikon butonu.
class _GalleryIconButton extends StatelessWidget {
  const _GalleryIconButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white24,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 40,
          height: 40,
          child: Icon(icon, size: 20, color: Colors.white),
        ),
      ),
    );
  }
}
