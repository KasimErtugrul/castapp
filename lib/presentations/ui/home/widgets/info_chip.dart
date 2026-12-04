// lib/presentations/ui/home/widgets/info_chip.dart
// Kişi kartındaki renk tonlu bilgi çipi (mavi / gri / yeşil).
import 'package:flutter/material.dart';

import '../../../../app/theme/theme_extensions.dart';

enum InfoChipTone { blue, grey, green }

class InfoChip extends StatelessWidget {
  const InfoChip(this.label, {super.key, required this.tone});

  final String label;
  final InfoChipTone tone;

  @override
  Widget build(BuildContext context) {
    late final Color bg;
    late final Color fg;
    switch (tone) {
      case InfoChipTone.blue:
        bg = context.appColors.infoBg;
        fg = context.appColors.infoFg;
        break;
      case InfoChipTone.green:
        bg = context.appColors.successBg;
        fg = context.appColors.successFg;
        break;
      case InfoChipTone.grey:
        bg = context.appColors.neutralBg;
        fg = context.appColors.neutralFg;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.3,
          color: fg,
        ),
      ),
    );
  }
}
