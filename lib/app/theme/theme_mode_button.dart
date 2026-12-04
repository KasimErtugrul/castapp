import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'theme_controller.dart';

/// AppBar'a konabilen tema seçici (Sistem / Açık / Koyu).
class ThemeModeButton extends StatelessWidget {
  const ThemeModeButton({super.key});

  static IconData _iconFor(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return Icons.light_mode_outlined;
      case ThemeMode.dark:
        return Icons.dark_mode_outlined;
      case ThemeMode.system:
        return Icons.brightness_auto_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
final controller = ThemeController.ensure();
    return Obx(() {
      final current = controller.mode.value;

      return PopupMenuButton<ThemeMode>(
        tooltip: 'Tema',
        icon: Icon(_iconFor(current)),
        initialValue: current,
        onSelected: controller.setMode,
        itemBuilder: (_) => const [
          PopupMenuItem(
            value: ThemeMode.system,
            child: _ThemeOption(
              icon: Icons.brightness_auto_outlined,
              label: 'Sistem',
            ),
          ),
          PopupMenuItem(
            value: ThemeMode.light,
            child: _ThemeOption(
              icon: Icons.light_mode_outlined,
              label: 'Açık',
            ),
          ),
          PopupMenuItem(
            value: ThemeMode.dark,
            child: _ThemeOption(
              icon: Icons.dark_mode_outlined,
              label: 'Koyu',
            ),
          ),
        ],
      );
    });
  }
}

class _ThemeOption extends StatelessWidget {
  const _ThemeOption({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20),
        const SizedBox(width: 12),
        Text(label),
      ],
    );
  }
}
