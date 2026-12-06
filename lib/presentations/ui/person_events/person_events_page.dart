// lib/presentations/ui/person_events/person_events_page.dart
// "Doğum Günleri & Ölüm Yıldönümleri" sayfası (ana sayfa appbar ikonu).
// Üstte bugünün olayları (doğanlar / ölüm yıldönümü), altta bu ayın
// gün gün zaman haritası. Kart/kaynak kişiye basınca kişi detayı açılır.
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../app/theme/theme_extensions.dart';
import '../../../app/utils/page_history_service.dart';
import '../../../data/models/person_month_event_model.dart';
import '../../controllers/person_events_controller.dart';
import '../common/tag_pill.dart';
import '../common/tmdb_image.dart';
import '../person_detail/person_detail_utils.dart';

class PersonEventsPage extends StatefulWidget {
  const PersonEventsPage({super.key});

  @override
  State<PersonEventsPage> createState() => _PersonEventsPageState();
}

class _PersonEventsPageState extends State<PersonEventsPage> {
  late final PersonEventsController _controller;

  @override
  void initState() {
    super.initState();
    _controller = Get.isRegistered<PersonEventsController>()
        ? Get.find<PersonEventsController>()
        : Get.put(PersonEventsController());

    _controller.fetchEvents();

    // "Açık Sayfalar" (recents) paneline kaydol.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !Get.isRegistered<PageHistoryService>()) return;
      Get.find<PageHistoryService>().upsertMeta(
        context,
        title: 'Doğum Günleri & Yıl Dönümleri',
        subtitle: 'Kişi Takvimi',
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.scheme.surface,
      appBar: AppBar(
        title: const Text(
          'Doğum Günleri & Yıl Dönümleri',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
        ),
      ),
      body: Obx(() {
        if (_controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        final error = _controller.errorMessage.value;
        if (error.isNotEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.cloud_off_outlined,
                      size: 48, color: context.scheme.outline),
                  const SizedBox(height: 12),
                  Text(
                    error,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: context.scheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: _controller.fetchEvents,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Tekrar Dene'),
                  ),
                ],
              ),
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: _controller.fetchEvents,
          child: _buildBody(context),
        );
      }),
    );
  }

  Widget _buildBody(BuildContext context) {
    final todayBirthdays = _controller.todayBirthdays;
    final todayDeaths = _controller.todayDeathAnniversaries;
    final timeline = _controller.monthTimeline;
    final monthName = monthsTr[DateTime.now().month - 1];

    if (todayBirthdays.isEmpty && todayDeaths.isEmpty && timeline.isEmpty) {
      return ListView(
        children: [
          const SizedBox(height: 160),
          Center(
            child: Text(
              'Bu ay için kayıtlı olay bulunamadı.',
              style: TextStyle(color: context.scheme.outline),
            ),
          ),
        ],
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        _SectionHeader(
          icon: Icons.cake_outlined,
          title: 'Bugün Doğanlar',
          count: todayBirthdays.length,
          color: context.appColors.infoFg,
        ),
        if (todayBirthdays.isEmpty)
          _EmptyLine(text: 'Bugün doğan kimse yok.')
        else
          for (final event in todayBirthdays)
            _PersonEventCard(event: event),
        const SizedBox(height: 20),
        _SectionHeader(
          icon: Icons.local_florist_outlined,
          title: 'Bugün Ölüm Yıldönümü',
          count: todayDeaths.length,
          color: context.appColors.accentFg,
        ),
        if (todayDeaths.isEmpty)
          _EmptyLine(text: 'Bugün ölüm yıldönümü olan kimse yok.')
        else
          for (final event in todayDeaths)
            _PersonEventCard(event: event),
        const SizedBox(height: 24),
        // ---- Bu ayın zaman haritası ----
        Row(
          children: [
            Icon(Icons.timeline_outlined,
                size: 20, color: context.scheme.onSurfaceVariant),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Bu Ayın Zaman Haritası ($monthName)',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        if (timeline.isEmpty)
          _EmptyLine(text: 'Bu ay için kayıtlı olay yok.')
        else
          for (final group in timeline)
            _TimelineDayGroup(
              group: group,
              isCurrentMonth: true,
            ),
      ],
    );
  }
}

/// Bölüm başlığı: ikon + başlık + adet rozeti.
class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.icon,
    required this.title,
    required this.count,
    required this.color,
  });

  final IconData icon;
  final String title;
  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
        ),
        TagPill(
          label: '$count',
          bgColor: context.scheme.surfaceContainerHighest,
          fgColor: context.scheme.onSurfaceVariant,
        ),
      ],
    );
  }
}

class _EmptyLine extends StatelessWidget {
  const _EmptyLine({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 4, left: 28),
      child: Text(
        text,
        style: TextStyle(fontSize: 13, color: context.scheme.outline),
      ),
    );
  }
}

/// Bugünün olay kartı: avatar + isim + rol/yaş satırı + yaş rozeti.
class _PersonEventCard extends StatelessWidget {
  const _PersonEventCard({required this.event});

  final PersonMonthEventModel event;

  void _openPerson() {
    final id = event.personId;
    if (id <= 0) return;
    Get.toNamed(
      '${AppRoutes.personDetail}?personId=$id',
      arguments: <String, Object?>{
        'personId': id,
        'title': event.personName,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final dept = event.knownForDepartment?.trim();
    final deptLabel = dept != null && dept.isNotEmpty
        ? (departmentLabels[dept] ?? dept)
        : null;

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(top: 10),
      color: event.isBirthday
          ? context.appColors.infoBg
          : context.appColors.accentBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: event.isBirthday
              ? context.appColors.infoFg.withValues(alpha: 0.25)
              : context.appColors.accentFg.withValues(alpha: 0.25),
        ),
      ),
      child: InkWell(
        onTap: _openPerson,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              ClipOval(
                child: SizedBox(
                  width: 48,
                  height: 48,
                  child: TmdbImage(
                    path: event.profilePath,
                    size: 'w185',
                    icon: Icons.person_outline,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            event.personName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Icon(
                          Icons.chevron_right,
                          size: 18,
                          color: context.scheme.onSurfaceVariant,
                        ),
                      ],
                    ),
                    if (deptLabel != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        deptLabel,
                        style: TextStyle(
                          fontSize: 12,
                          color: context.scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              TagPill(
                label: _yearsLabel,
                bgColor: event.isBirthday
                    ? context.appColors.infoFg.withValues(alpha: 0.15)
                    : context.appColors.accentFg.withValues(alpha: 0.15),
                fgColor: event.isBirthday
                    ? context.appColors.infoFg
                    : context.appColors.accentFg,
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Yaş / yıl dönümü etiketi.
  String get _yearsLabel {
    final years = event.years;
    if (event.isBirthday) {
      if (years == null) return 'Doğum günü';
      return event.isAlive ? '$years yaşında' : '$years yaşında olurdu';
    }
    return years == null ? 'Ölüm yıldönümü' : '$years. yıldönümü';
  }
}

/// Zaman haritasında tek gün: solda gün rozeti + dikey çizgi,
/// sağda o günün olay satırları (doğum / yıldönümü karışık).
class _TimelineDayGroup extends StatelessWidget {
  const _TimelineDayGroup({
    required this.group,
    required this.isCurrentMonth,
  });

  final PersonEventDayGroup group;
  final bool isCurrentMonth;

  @override
  Widget build(BuildContext context) {
    final isToday = group.hasToday;
    final monthName = monthsTr[DateTime.now().month - 1];

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Gün rozeti sütunu
          SizedBox(
            width: 58,
            child: Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Column(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isToday
                            ? Theme.of(context).colorScheme.primary
                            : context.scheme.surfaceContainerHighest,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        '${group.day}',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: isToday
                              ? Theme.of(context).colorScheme.onPrimary
                              : context.scheme.onSurface,
                        ),
                      ),
                    ),
                    Text(
                      isToday ? 'BUGÜN' : monthName,
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.4,
                        color: isToday
                            ? Theme.of(context).colorScheme.primary
                            : context.scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Dikey çizgi
          Container(
            width: 2,
            margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
            color: context.scheme.outlineVariant.withValues(alpha: 0.5),
          ),
          // O günün olayları
          Expanded(
            child: Column(
              children: [
                for (final event in group.events)
                  _TimelineEventRow(event: event),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Zaman haritası satırı: kompakt kişi satırı; başta olay ikonu.
class _TimelineEventRow extends StatelessWidget {
  const _TimelineEventRow({required this.event});

  final PersonMonthEventModel event;

  void _openPerson() {
    final id = event.personId;
    if (id <= 0) return;
    Get.toNamed(
      '${AppRoutes.personDetail}?personId=$id',
      arguments: <String, Object?>{
        'personId': id,
        'title': event.personName,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final dept = event.knownForDepartment?.trim();
    final deptLabel = dept != null && dept.isNotEmpty
        ? (departmentLabels[dept] ?? dept)
        : null;

    return InkWell(
      onTap: _openPerson,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
        child: Row(
          children: [
            Icon(
              event.isBirthday
                  ? Icons.cake_outlined
                  : Icons.local_florist_outlined,
              size: 16,
              color: event.isBirthday
                  ? context.appColors.infoFg
                  : context.appColors.accentFg,
            ),
            const SizedBox(width: 8),
            ClipOval(
              child: SizedBox(
                width: 38,
                height: 38,
                child: TmdbImage(
                  path: event.profilePath,
                  size: 'w154',
                  icon: Icons.person_outline,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event.personName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    '${_rowYearsText}'
                    '${deptLabel != null ? ' • $deptLabel' : ''}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11.5,
                      color: context.scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            if (event.isToday) ...[
              const SizedBox(width: 6),
              TagPill(
                label: 'BUGÜN',
                bgColor: Theme.of(context).colorScheme.primaryContainer,
                fgColor: Theme.of(context).colorScheme.onPrimaryContainer,
              ),
            ],
          ],
        ),
      ),
    );
  }

  String get _rowYearsText {
    final years = event.years;
    if (event.isBirthday) {
      if (years == null) return 'Doğum günü';
      return event.isAlive ? '$years yaşına giriyor' : '$years yaşında olurdu';
    }
    return years == null ? 'Ölüm yıldönümü' : '$years. ölüm yıldönümü';
  }
}
