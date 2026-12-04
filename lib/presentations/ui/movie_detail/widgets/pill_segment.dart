// lib/presentations/ui/movie_detail/widgets/pill_segment.dart
// Sekme seçici pill segmentleri (Kadro/Medya/Vizyon ülkeleri sekmeleri).
import 'package:flutter/material.dart';

import '../../../../app/theme/theme_extensions.dart';

class PillSegment extends StatelessWidget {
  const PillSegment({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: selected
              ? context.scheme.surfaceContainerLowest
              : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: selected
                ? context.scheme.primary
                : context.scheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

/// Pill segment grubunun dış kabı (koyu zemin + yuvarlak köşe).
class PillSegmentGroup extends StatelessWidget {
  const PillSegmentGroup({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: context.scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: children),
    );
  }
}
