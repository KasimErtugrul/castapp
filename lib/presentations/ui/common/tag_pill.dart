// lib/presentations/ui/common/tag_pill.dart
// Etiket / rozet pill'i. Kişi detayı kartlarında ve üst bilgisinde kullanılır.
import 'package:flutter/material.dart';

class TagPill extends StatelessWidget {
  const TagPill({
    super.key,
    required this.label,
    required this.bgColor,
    required this.fgColor,
  });

  final String label;
  final Color bgColor;
  final Color fgColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(7),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: fgColor,
        ),
      ),
    );
  }
}
