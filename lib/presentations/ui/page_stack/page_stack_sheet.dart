// lib/presentations/ui/page_stack/page_stack_sheet.dart
// "Açık Sayfalar" paneli: Android'in recents (kare) ekranı tarzında,
// Navigator stack'inde açık olan sayfaları kartlar halinde gösterir.
// - Karta dokun: o sayfaya tek hamlede dön (üstteki sayfalar kapanır).
// - Karttaki X: o sayfayı stack'ten kaldır.
// - "Ana Sayfaya Dön": tüm ara sayfaları kapatıp başa dön.
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/theme/theme_extensions.dart';
import '../../../../app/utils/page_history_service.dart';

/// Paneli açar; app bar'lardaki katman (layers) butonundan çağrılır.
Future<void> showOpenPagesSheet(BuildContext context) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black54,
    builder: (_) => const _PageStackSheet(),
  );
}

class _PageStackSheet extends StatelessWidget {
  const _PageStackSheet();

  @override
  Widget build(BuildContext context) {
    final service = Get.find<PageHistoryService>();
    final sheetHeight = MediaQuery.sizeOf(context).height * 0.75;

    return Container(
      height: sheetHeight,
      decoration: BoxDecoration(
        color: context.scheme.surfaceContainerLowest,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // Tutamak çubuğu
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(top: 10, bottom: 4),
              decoration: BoxDecoration(
                color: context.scheme.outlineVariant.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          _buildHeader(context, service),
          Divider(
            height: 1,
            thickness: 1,
            color: context.scheme.outlineVariant.withValues(alpha: 0.40),
          ),
          Expanded(
            child: Obx(() => _buildGrid(context, service)),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, PageHistoryService service) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
      child: Row(
        children: [
          Icon(Icons.layers_outlined, size: 20, color: context.scheme.primary),
          const SizedBox(width: 8),
          Obx(() => Text(
                'Açık Sayfalar (${service.entries.length})',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: context.scheme.onSurface,
                ),
              )),
          const Spacer(),
          TextButton.icon(
            onPressed: () {
              Navigator.of(context).pop(); // paneli kapat
              service.goHome();
            },
            icon: Icon(Icons.home_outlined, size: 18),
            label: const Text('Ana Sayfaya Dön'),
            style: TextButton.styleFrom(
              foregroundColor: context.scheme.primary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGrid(BuildContext context, PageHistoryService service) {
    final entries = service.entries.reversed.toList(growable: false);

    if (entries.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.inbox_outlined,
              size: 36,
              color: context.scheme.onSurfaceVariant,
            ),
            const SizedBox(height: 8),
            Text(
              'Şu an açık sayfa yok.',
              style: TextStyle(
                fontSize: 13,
                color: context.scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.92,
      ),
      itemCount: entries.length,
      itemBuilder: (context, index) {
        return _PageCard(
          entry: entries[index],
          isCurrent: index == 0, // ters sıralı listede ilk kart = o an görünen
          service: service,
        );
      },
    );
  }
}

/// Tek bir açık sayfa kartı: görsel + başlık + tür etiketi + X butonu.
class _PageCard extends StatelessWidget {
  const _PageCard({
    required this.entry,
    required this.isCurrent,
    required this.service,
  });

  final PageHistoryEntry entry;
  final bool isCurrent;
  final PageHistoryService service;

  @override
  Widget build(BuildContext context) {
    final image = entry.imageUrl;
    final title = entry.title.trim().isNotEmpty
        ? entry.title
        : PageHistoryService.fallbackSubtitle(entry.name);
    final subtitle =
        entry.subtitle ?? PageHistoryService.fallbackSubtitle(entry.name);

    return GestureDetector(
      onTap: () {
        Navigator.of(context).pop(); // paneli kapat
        service.jumpTo(entry);
      },
      child: Container(
        decoration: BoxDecoration(
          color: context.scheme.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isCurrent
                ? context.scheme.primary.withValues(alpha: 0.85)
                : context.scheme.outlineVariant.withValues(alpha: 0.40),
            width: isCurrent ? 1.6 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.10),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Görsel alanı
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  (image != null && image.isNotEmpty)
                      ? Image.network(
                          image,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => Container(
                            color: context.scheme.surfaceContainerLow,
                            child: Icon(
                              entry.isHome
                                  ? Icons.home_outlined
                                  : Icons.movie_outlined,
                              size: 30,
                              color: context.scheme.onSurfaceVariant,
                            ),
                          ),
                        )
                      : Container(
                          color: context.scheme.surfaceContainerLow,
                          child: Icon(
                            entry.isHome
                                ? Icons.home_outlined
                                : Icons.movie_outlined,
                            size: 30,
                            color: context.scheme.onSurfaceVariant,
                          ),
                        ),
                  // Alt karartma + başlık
                  Align(
                    alignment: Alignment.bottomLeft,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.fromLTRB(10, 24, 28, 8),
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Colors.transparent, Colors.black87],
                        ),
                      ),
                      child: Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                          height: 1.2,
                        ),
                      ),
                    ),
                  ),
                  if (isCurrent)
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: context.scheme.primary,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: const Text(
                          'ŞU AN',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            letterSpacing: 0.4,
                          ),
                        ),
                      ),
                    ),
                  // Kapat (X) butonu
                  Positioned(
                    top: 4,
                    right: 4,
                    child: Material(
                      color: Colors.black.withValues(alpha: 0.45),
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: entry.isHome
                            ? null
                            : () => service.closePage(entry),
                        child: SizedBox(
                          width: 28,
                          height: 28,
                          child: Icon(
                            Icons.close,
                            size: 16,
                            color: entry.isHome
                                ? Colors.white38
                                : Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Alt bilgi şeridi
            Container(
              color: context.scheme.surfaceContainerLow,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              child: Row(
                children: [
                  Icon(
                    entry.isHome
                        ? Icons.home_outlined
                        : Icons.splitscreen_outlined,
                    size: 13,
                    color: context.scheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 11,
                        color: context.scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
