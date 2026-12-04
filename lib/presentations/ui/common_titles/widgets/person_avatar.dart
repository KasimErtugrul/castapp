// lib/presentations/ui/common_titles/widgets/person_avatar.dart
// Kişi avatarı: TMDB fotoğrafı varsa göster, yoksa baş harf.
import 'package:flutter/material.dart';

import '../../../../app/theme/theme_extensions.dart';
import '../../common/tmdb_image.dart';

class PersonAvatar extends StatelessWidget {
  const PersonAvatar({
    super.key,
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
      backgroundImage: NetworkImage('$tmdbImageBase/w185$formatted'),
    );
  }
}
