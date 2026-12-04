// lib/presentation/pages/home/my_home_page.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../data/datasource/remote/remote_datasource.dart';
import '../../controllers/person_list_controller.dart';
import 'widgets/person_card_widget.dart';
import '../../../app/theme/theme_extensions.dart';
import '../../../app/theme/theme_mode_button.dart';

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
      if (!_tabController.indexIsChanging) {
        _controller.onTabChanged(_tabController.index);
      }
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
    final scrollController = _scrollControllers[localization]!;
    final state = _controller.stateFor(localization);

    return Obx(() {
      final items = state.items;
      final isLoading = state.isLoading.value;
      final isMoreLoading = state.isMoreLoading.value;
      final errorMessage = state.errorMessage.value;
      final loadMoreError = state.loadMoreError.value;

      if (isLoading && items.isEmpty) {
        return const Center(child: CircularProgressIndicator());
      }

      if (errorMessage.isNotEmpty && items.isEmpty) {
        return _ErrorView(
          message: errorMessage,
          onRetry: () => _controller.retryInitial(localization),
        );
      }

      if (items.isEmpty) {
        return RefreshIndicator(
          onRefresh: () => _controller.refreshTab(localization),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: const [
              SizedBox(height: 220),
              Center(child: Text('Kayıt bulunamadı')),
            ],
          ),
        );
      }

      final showFooter = isMoreLoading || loadMoreError;

      return RefreshIndicator(
        onRefresh: () => _controller.refreshTab(localization),
        child: ListView.builder(
          controller: scrollController,
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 20),
          itemCount: items.length + (showFooter ? 1 : 0),
          itemBuilder: (context, index) {
            if (index == items.length) {
              if (isMoreLoading) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Center(child: CircularProgressIndicator()),
                );
              }

              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Daha fazla kayıt yüklenemedi.',
                      style: TextStyle(
                        fontSize: 13,
                        color: context.scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextButton.icon(
                      onPressed: () => _controller.retryLoadMore(localization),
                      icon: const Icon(Icons.refresh, size: 18),
                      label: const Text('Tekrar dene'),
                    ),
                  ],
                ),
              );
            }

            final person = items[index];

            // Kart oluşturulduğunda "görüldü" olarak işaretle (biriktirilip toplu gönderilir).
            // NOT: Modelindeki alan adı farklıysa (örn. id) burayı değiştir.
            _controller.onPersonShown(person.personId);

            return PersonInstagramCard(
              person: person,
              onTap: () {
                // İsteğe bağlı detay aksiyonu
              },
            );
          },
        ),
      );
    });
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: 48, color: context.scheme.outline),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: context.scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Tekrar dene'),
            ),
          ],
        ),
      ),
    );
  }
}
