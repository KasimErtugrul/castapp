// lib/presentations/ui/root/root_shell.dart
// Uygulamanın alt gezinme çubuğu (BottomNavigationBar):
// Ana Sayfa / Ara / Ayarlar. IndexedStack ile her sekmenin durumu
// (kaydırma konumu, arama metni, sekme seçimi) geçişte korunur;
// detay sayfaları üstüne Get.toNamed ile push edilir.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../app/settings/settings_service.dart';
import '../../../app/theme/theme_extensions.dart';
import '../home/home_page.dart';
import '../search/search_page.dart';
import '../settings/settings_page.dart';

class RootShellPage extends StatefulWidget {
  const RootShellPage({super.key});

  @override
  State<RootShellPage> createState() => _RootShellPageState();
}

class _RootShellPageState extends State<RootShellPage> {
  int _currentIndex = 0;

  static const List<_ShellTab> _tabs = [
    _ShellTab(label: 'Ana Sayfa', icon: Icons.home_outlined, selectedIcon: Icons.home),
    _ShellTab(label: 'Ara', icon: Icons.search_outlined, selectedIcon: Icons.search),
    _ShellTab(label: 'Ayarlar', icon: Icons.settings_outlined, selectedIcon: Icons.settings),
  ];

  void _onTabTapped(int index) {
    if (index == _currentIndex) return;
    if (SettingsService.tryGet()?.hapticFeedback.value ?? true) {
      HapticFeedback.selectionClick();
    }
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.scheme.surface,
      body: IndexedStack(
        index: _currentIndex,
        children: const [
          MyHomePage(),
          SearchPage(),
          SettingsPage(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: _onTabTapped,
        // Görünüm ayarından bağımsız olarak etiketler hep görünsün.
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: [
          for (final tab in _tabs)
            NavigationDestination(
              icon: Icon(tab.icon),
              selectedIcon: Icon(tab.selectedIcon),
              label: tab.label,
            ),
        ],
      ),
    );
  }
}

class _ShellTab {
  const _ShellTab({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}
