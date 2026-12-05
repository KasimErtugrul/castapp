// lib/presentations/ui/person_detail/widgets/media_tab.dart
// "Medya" sekmesi: kişinin profil fotoğrafları 3 sütunlu grid.
// Bir fotoğrafa basınca film detayındakiyle aynı tam ekran
// ImageGalleryPage açılır (Hero animasyonlu).
import 'package:flutter/material.dart';

import '../../../../app/theme/theme_extensions.dart';
// Bu dosyada film modelinden yalnızca Backdrop kullanılır; Images/Cast/
// ExternalIds hem film hem kişi modelinde tanımlı olduğundan `show`
// ile yalnız Backdrop alınır (ambiguous_import hatası ve ileride
// oluşabilecek çakışmalar önlenir).
import '../../../../data/models/movie_detail_model.dart' show Backdrop;
import '../../../../data/models/person_detail_model.dart';
import '../../movie_detail/widgets/image_gallery_page.dart';
import '../../common/tmdb_image.dart';

/// Kişinin profil fotoğraflarını galerinin kullandığı [Backdrop]
/// listesine çevirir: ImageGalleryPage yalnızca filePath (ve boyut
/// bilgileri) ile çalışır, bu yüzden aynı galeri birebir kullanılabilir.
List<Backdrop> personGalleryItems(Images? images) {
  final profiles = (images?.profiles ?? const <Profile>[])
      .where((p) => p.filePath != null && p.filePath!.trim().isNotEmpty)
      .toList();
  return profiles
      .map(
        (p) => Backdrop(
          aspectRatio: p.aspectRatio,
          height: p.height,
          iso31661: p.iso31661,
          iso6391: p.iso6391,
          filePath: p.filePath,
          voteAverage: p.voteAverage,
          voteCount: p.voteCount,
          width: p.width,
        ),
      )
      .toList();
}

/// Kişi galerisini verilen indeksten açar; liste boşsa hiçbir şey yapmaz.
void openPersonGallery(
  BuildContext context, {
  required List<Backdrop> items,
  required String personName,
  int initialIndex = 0,
}) {
  if (items.isEmpty) return;
  ImageGalleryPage.push(
    context,
    items: items,
    initialIndex: initialIndex.clamp(0, items.length - 1),
    title: personName,
  );
}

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
    final galleryItems = personGalleryItems(images);

    if (galleryItems.isEmpty) {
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
        itemCount: galleryItems.length,
        itemBuilder: (context, index) {
          return GestureDetector(
            // Fotoğrafa basınca tam ekran galeri o kareyle açılır.
            onTap: () => openPersonGallery(
              context,
              items: galleryItems,
              personName: personName,
              initialIndex: index,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              // Galerideki Hero ile aynı tag: açılışta büyüme
              // animasyonu yapar.
              child: Hero(
                tag: 'media-${galleryItems[index].filePath}',
                child: TmdbImage(
                  path: galleryItems[index].filePath,
                  size: 'w342',
                  icon: Icons.person_outline,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
