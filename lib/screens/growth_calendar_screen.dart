import 'package:flutter/material.dart';

import '../models/growth_models.dart';
import '../theme/app_theme.dart';
import '../viewmodels/growth_calendar_view_model.dart';
import '../widgets/calendar_month.dart';
import '../widgets/keyboard_safe_bottom_sheet.dart';
import 'category_manager_screen.dart';
import 'child_picker_screen.dart';
import 'quick_record_sheet.dart';
import 'settings_panel.dart';
import 'statistics_panel.dart';

enum AppSection { health, study, statistics, settings }

class GrowthCalendarScreen extends StatefulWidget {
  const GrowthCalendarScreen({required this.viewModel, super.key});

  final GrowthCalendarViewModel viewModel;

  @override
  State<GrowthCalendarScreen> createState() => _GrowthCalendarScreenState();
}

class _GrowthCalendarScreenState extends State<GrowthCalendarScreen> {
  AppSection _section = AppSection.health;

  CategoryKind get _kind =>
      _section == AppSection.study ? CategoryKind.study : CategoryKind.health;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.viewModel,
      builder: (context, _) {
        final child = widget.viewModel.activeChild;
        return Scaffold(
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 680),
                child: CustomScrollView(
                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
                      sliver: SliverToBoxAdapter(
                        child: Column(
                          children: [
                            _Header(
                              childName: child.name,
                              childEmoji: child.emoji,
                              onChildTap: () => Navigator.push(
                                context,
                                MaterialPageRoute<void>(
                                  builder: (_) => ChildPickerScreen(
                                    viewModel: widget.viewModel,
                                  ),
                                ),
                              ),
                              onManageTap:
                                  _section == AppSection.statistics ||
                                      _section == AppSection.settings
                                  ? null
                                  : () => Navigator.push(
                                      context,
                                      MaterialPageRoute<void>(
                                        builder: (_) => CategoryManagerScreen(
                                          viewModel: widget.viewModel,
                                          childId: child.id,
                                          kind: _kind,
                                        ),
                                      ),
                                    ),
                            ),
                            const SizedBox(height: 18),
                            _SectionTabs(
                              selected: _section,
                              onChanged: (value) =>
                                  setState(() => _section = value),
                            ),
                            const SizedBox(height: 20),
                          ],
                        ),
                      ),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      sliver: SliverToBoxAdapter(
                        child: switch (_section) {
                          AppSection.statistics => StatisticsPanel(
                            viewModel: widget.viewModel,
                            childId: child.id,
                          ),
                          AppSection.settings => SettingsPanel(
                            viewModel: widget.viewModel,
                          ),
                          _ => Column(
                            children: [
                              MonthNavigator(
                                month: widget.viewModel.focusedMonth,
                                onPrevious: widget.viewModel.previousMonth,
                                onNext: widget.viewModel.nextMonth,
                                onToday: widget.viewModel.goToToday,
                              ),
                              const SizedBox(height: 13),
                              CalendarMonth(
                                viewModel: widget.viewModel,
                                childId: child.id,
                                month: widget.viewModel.focusedMonth,
                                kind: _kind,
                                onDateTap: (date) =>
                                    _openRecordSheet(child.id, date, _kind),
                              ),
                              const SizedBox(height: 12),
                              _CalendarHint(kind: _kind),
                              const SizedBox(height: 28),
                            ],
                          ),
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _openRecordSheet(
    String childId,
    DateTime date,
    CategoryKind kind,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => KeyboardSafeBottomSheet(
        child: QuickRecordSheet(
          viewModel: widget.viewModel,
          childId: childId,
          date: date,
          kind: kind,
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.childName,
    required this.childEmoji,
    required this.onChildTap,
    required this.onManageTap,
  });

  final String childName;
  final String childEmoji;
  final VoidCallback onChildTap;
  final VoidCallback? onManageTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: onChildTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.skyPale,
                      borderRadius: BorderRadius.circular(17),
                    ),
                    child: Text(
                      childEmoji,
                      style: const TextStyle(fontSize: 27),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            childName,
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          const Icon(
                            Icons.keyboard_arrow_down_rounded,
                            size: 22,
                          ),
                        ],
                      ),
                      const Text(
                        '은선우 · 우리 아이 성장 캘린더',
                        style: TextStyle(
                          color: AppColors.muted,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        if (onManageTap != null)
          IconButton.filledTonal(
            tooltip: '항목 관리',
            onPressed: onManageTap,
            icon: const Icon(Icons.tune_rounded),
          ),
      ],
    );
  }
}

class _SectionTabs extends StatelessWidget {
  const _SectionTabs({required this.selected, required this.onChanged});

  final AppSection selected;
  final ValueChanged<AppSection> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: const Color(0xFFF0EEE8),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          _SectionTab(
            label: '건강',
            icon: '🏥',
            selected: selected == AppSection.health,
            onTap: () => onChanged(AppSection.health),
          ),
          _SectionTab(
            label: '학습',
            icon: '📚',
            selected: selected == AppSection.study,
            onTap: () => onChanged(AppSection.study),
          ),
          _SectionTab(
            label: '통계',
            icon: '📊',
            selected: selected == AppSection.statistics,
            onTap: () => onChanged(AppSection.statistics),
          ),
          _SectionTab(
            label: '설정',
            icon: '⚙️',
            selected: selected == AppSection.settings,
            onTap: () => onChanged(AppSection.settings),
          ),
        ],
      ),
    );
  }
}

class _SectionTab extends StatelessWidget {
  const _SectionTab({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          height: 48,
          decoration: BoxDecoration(
            color: selected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
            boxShadow: selected
                ? const [
                    BoxShadow(
                      color: Color(0x14000000),
                      blurRadius: 10,
                      offset: Offset(0, 3),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(icon, style: const TextStyle(fontSize: 17)),
              const SizedBox(width: 5),
              Text(
                label,
                style: TextStyle(
                  color: selected ? AppColors.ink : AppColors.muted,
                  fontWeight: selected ? FontWeight.w900 : FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CalendarHint extends StatelessWidget {
  const _CalendarHint({required this.kind});

  final CategoryKind kind;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      decoration: BoxDecoration(
        color: AppColors.greenPale,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.touch_app_rounded,
            color: Color(0xFF6EAD4B),
            size: 21,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              '날짜를 누르고 ${kind == CategoryKind.health ? '건강' : '학습'} 기록을 체크하세요. 입력 즉시 자동 저장돼요.',
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
