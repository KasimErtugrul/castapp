// lib/presentations/ui/person_detail/person_detail_page.dart
// Kişi detayı sayfası: NestedScrollView + yapışkan TabBar + 3 sekme.
// App bar'daki katman butonu "Açık Sayfalar" (recents) panelini açar.
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/theme_extensions.dart';
import '../../../app/utils/page_history_service.dart';
import '../../../data/models/person_detail_model.dart';
import '../../controllers/person_detail_controller.dart';
import '../movie_detail/movie_detail_helpers.dart';
import '../page_stack/page_stack_sheet.dart';
import 'person_detail_utils.dart';
import 'widgets/about_tab.dart';
import 'widgets/credits_tab.dart';
import 'widgets/media_tab.dart';
import 'widgets/profile_header.dart';
import 'stats/person_stats_tab.dart';

class PersonDetailPage extends StatefulWidget {
  const PersonDetailPage({super.key, required this.personId});

  final int personId;

  @override
  State<PersonDetailPage> createState() => _PersonDetailPageState();
}

class _PersonDetailPageState extends State<PersonDetailPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  late final PersonDetailController _controller;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _controller = Get.find<PersonDetailController>();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _controller.ensureLoaded(widget.personId);
    });
  }

  @override
  void didUpdateWidget(covariant PersonDetailPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.personId != widget.personId) {
      _tabController.animateTo(0);
      _controller.fetchPersonDetails(widget.personId);
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.scheme.surface,
      body: Obx(() {
        if (_controller.isLoading.value &&
            _controller.personDetail.value == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Kişi Detayı')),
            body: const Center(child: CircularProgressIndicator()),
          );
        }

        final detail = _controller.personDetail.value;
        if (detail == null) {
          final msg = _controller.errorMessage.value.isNotEmpty
              ? _controller.errorMessage.value
              : 'Kişi bilgisi bulunamadı.';
          return Scaffold(
            appBar: AppBar(title: const Text('Kişi Detayı')),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.person_off_outlined,
                      size: 48,
                      color: context.scheme.outline,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      msg,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: context.scheme.onSurfaceVariant),
                    ),
                    if (widget.personId > 0) ...[
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        onPressed: () =>
                            _controller.fetchPersonDetails(widget.personId),
                        icon: const Icon(Icons.refresh),
                        label: const Text('Tekrar Dene'),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        }

        return PersonDetailContent(
          detail: detail,
          tabController: _tabController,
          isRefreshing: _controller.isLoading.value,
          onRefresh: () =>
              _controller.fetchPersonDetails(detail.id ?? widget.personId),
        );
      }),
    );
  }
}

/// Kişi detayının ana içeriği: profil başlığı + sekmeler.
class PersonDetailContent extends StatelessWidget {
  const PersonDetailContent({
    super.key,
    required this.detail,
    required this.tabController,
    required this.isRefreshing,
    required this.onRefresh,
  });

  final PersonDetailModel detail;
  final TabController tabController;
  final bool isRefreshing;
  final Future<void> Function() onRefresh;

  String get _displayName {
    final trimmed = detail.name?.trim();
    if (trimmed != null && trimmed.isNotEmpty) return trimmed;
    return 'İsimsiz Kişi';
  }

  String? get _departmentText {
    final dept = detail.knownForDepartment?.trim();
    if (dept == null || dept.isEmpty) return null;
    return departmentLabels[dept] ?? dept;
  }

  /// Bu sayfayı "Açık Sayfalar" paneline kaydeder: kart başlığı = kişi adı,
  /// kart görseli = profil fotoğrafı.
  void _registerInHistory(BuildContext context) {
    if (!Get.isRegistered<PageHistoryService>()) return;

    Get.find<PageHistoryService>().upsertMeta(
      context,
      title: _displayName,
      subtitle: 'Kişi Detayı',
      imageUrl: movieImageUrl(detail.profilePath, size: 'w185'),
    );
  }

  @override
  Widget build(BuildContext context) {
    // "Açık Sayfalar" kartını güncelle (build sırasında RxList'e dokunmamak
    // için postFrame ile).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!context.mounted) return;
      _registerInHistory(context);
    });

    final castCount = detail.combinedCredits?.cast?.length ?? 0;
    final crewCount = detail.combinedCredits?.crew?.length ?? 0;
    final mediaCount = detail.images?.profiles?.length ?? 0;

    return NestedScrollView(
      headerSliverBuilder: (context, innerBoxIsScrolled) {
        return [
          // 1. EN ÜSTTE STANDART APP BAR
          SliverAppBar(
            pinned: true,
            floating: false,
            elevation: 0,
            backgroundColor: context.scheme.surfaceContainerLowest,
            foregroundColor: context.scheme.onSurface,
            title: Text(
              _displayName,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.layers_outlined),
                tooltip: 'Açık sayfalar',
                onPressed: () => showOpenPagesSheet(context),
              ),
              if (isRefreshing)
                const Padding(
                  padding: EdgeInsets.only(right: 16),
                  child: Center(
                    child: SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                ),
            ],
          ),
          // 2. APP BAR'IN ALTINDA PROFİL BİLGİLERİ
          SliverToBoxAdapter(
            child: PersonProfileHeader(
              detail: detail,
              displayName: _displayName,
              departmentText: _departmentText,
              castCount: castCount,
              crewCount: crewCount,
              mediaCount: mediaCount,
            ),
          ),
          // 3. PROFİLİN ALTINDA TABBAR (Yukarı kaydırınca AppBar'ın altına yapışır)
          SliverPersistentHeader(
            pinned: true,
            delegate: TabBarDelegate(
              TabBar(
                controller: tabController,
                labelColor: Theme.of(context).colorScheme.primary,
                unselectedLabelColor: context.scheme.onSurfaceVariant,
                indicatorWeight: 2.5,
                tabs: [
                  const Tab(text: 'Hakkında'),
                  Tab(text: 'Yapımlar (${castCount + crewCount})'),
                  Tab(text: 'Medya ($mediaCount)'),
                  const Tab(text: 'İstatistikler'),
                ],
              ),
              context.scheme.surfaceContainerLowest,
            ),
          ),
        ];
      },
      body: TabBarView(
        controller: tabController,
        children: [
          PersonAboutTab(detail: detail, onRefresh: onRefresh),
          PersonCreditsTab(
            combinedCredits: detail.combinedCredits,
            birthday: detail.birthday,
            onRefresh: onRefresh,
          ),
          PersonMediaTab(
            images: detail.images,
            personName: _displayName,
            onRefresh: onRefresh,
          ),
          PersonStatsTab(combinedCredits: detail.combinedCredits),
        ],
      ),
    );
  }
}

/// TabBar'ın en üste yapışmasını sağlayan delegate.
class TabBarDelegate extends SliverPersistentHeaderDelegate {
  TabBarDelegate(this.tabBar, this.backgroundColor);
  final TabBar tabBar;
  final Color backgroundColor;

  @override
  double get minExtent => tabBar.preferredSize.height;
  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(color: backgroundColor, child: tabBar);
  }

  @override
  bool shouldRebuild(TabBarDelegate oldDelegate) =>
      tabBar != oldDelegate.tabBar ||
      backgroundColor != oldDelegate.backgroundColor;
}
