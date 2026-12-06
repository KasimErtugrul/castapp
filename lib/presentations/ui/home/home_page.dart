// lib/presentations/ui/home/home_page.dart
// Ana sayfa: Yerli / Yabancı / Karışık sekmeleri ve sonsuz kaydırma dinleyicileri.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../app/settings/settings_service.dart';
import '../../../app/theme/theme_extensions.dart';
import '../../../app/theme/theme_mode_button.dart';
import '../../../data/datasource/remote/remote_datasource.dart';
import '../../controllers/person_list_controller.dart';
import 'widgets/person_feed_view.dart';

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  late final PersonListController _controller;

  final Map<PersonLocalization, ScrollController> _scrollControllers = {
    PersonLocalization.yerli: ScrollController(),
    PersonLocalization.yabanci: ScrollController(),
    PersonLocalization.karisik: ScrollController(),
  };

  @override
  void initState() {
    super.initState();
    _controller = Get.find<PersonListController>();

    final initialIndex = _controller.selectedTabIndex.value.clamp(0, 2);
    _tabController = TabController(
      length: 3,
      vsync: this,
      initialIndex: initialIndex,
    );

    _tabController.addListener(() {
      // Sekme geçişinde kısa titreşim (Ayarlar > Görünüm > Titreşim'den
      // kapatılabilir).
      if (_tabController.indexIsChanging) {
        if (SettingsService.tryGet()?.hapticFeedback.value ?? true) {
          HapticFeedback.selectionClick();
        }
        return;
      }
      _controller.onTabChanged(_tabController.index);
    });

    for (final entry in _scrollControllers.entries) {
      final localization = entry.key;
      final scrollController = entry.value;
      scrollController.addListener(() {
        _onScroll(localization, scrollController);
      });
    }
  }

  void _onScroll(
    PersonLocalization localization,
    ScrollController scrollController,
  ) {
    if (!scrollController.hasClients) return;
    final maxScroll = scrollController.position.maxScrollExtent;
    final currentScroll = scrollController.position.pixels;

    if (currentScroll >= maxScroll - 250) {
      _controller.fetchNextPageFor(localization);
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    for (final controller in _scrollControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.scheme.surface,
      appBar: AppBar(
        title: const Text('Person List'),
        actions: [
          const ThemeModeButton(),
          IconButton(
            tooltip: 'Ortak Yapımlar',
            icon: const Icon(Icons.movie_filter_outlined),
            onPressed: () => Get.toNamed(AppRoutes.commonTitles),
          ),
          IconButton(
            tooltip: 'Kim Bu?',
            icon: const Icon(Icons.quiz_outlined),
            onPressed: () => Get.toNamed(AppRoutes.whoIsThis),
          ),
          IconButton(
            tooltip: 'Doğum Günleri & Ölüm Yıldönümleri',
            icon: const Icon(Icons.cake_outlined),
            onPressed: () => Get.toNamed(AppRoutes.personEvents),
          ),
          // Ayarlar artık alt gezinme çubuğundan (RootShellPage) açılıyor.
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Yerli'),
            Tab(text: 'Yabancı'),
            Tab(text: 'Karışık'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildTabFeed(PersonLocalization.yerli),
          _buildTabFeed(PersonLocalization.yabanci),
          _buildTabFeed(PersonLocalization.karisik),
        ],
      ),
    );
  }

  Widget _buildTabFeed(PersonLocalization localization) {
    return PersonFeedView(
      controller: _controller,
      localization: localization,
      scrollController: _scrollControllers[localization]!,
    );
  }
}
