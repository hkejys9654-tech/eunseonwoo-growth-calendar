import 'package:flutter/material.dart';

import '../models/growth_models.dart';
import '../theme/app_theme.dart';
import '../viewmodels/growth_calendar_view_model.dart';

class MonthNavigator extends StatelessWidget {
  const MonthNavigator({
    required this.month,
    required this.onPrevious,
    required this.onNext,
    required this.onToday,
    super.key,
  });

  final DateTime month;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onToday;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton.filledTonal(
          tooltip: '이전 달',
          onPressed: onPrevious,
          icon: const Icon(Icons.chevron_left_rounded),
        ),
        Expanded(
          child: Text(
            '${month.year}년 ${month.month}월',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        TextButton(onPressed: onToday, child: const Text('오늘')),
        IconButton.filledTonal(
          tooltip: '다음 달',
          onPressed: onNext,
          icon: const Icon(Icons.chevron_right_rounded),
        ),
      ],
    );
  }
}

class CalendarMonth extends StatelessWidget {
  const CalendarMonth({
    required this.viewModel,
    required this.childId,
    required this.month,
    required this.kind,
    required this.onDateTap,
    super.key,
  });

  final GrowthCalendarViewModel viewModel;
  final String childId;
  final DateTime month;
  final CategoryKind kind;
  final ValueChanged<DateTime> onDateTap;

  static const weekdays = ['월', '화', '수', '목', '금', '토', '일'];

  @override
  Widget build(BuildContext context) {
    final firstDay = DateTime(month.year, month.month);
    final leadingDays = firstDay.weekday - DateTime.monday;
    final startDate = firstDay.subtract(Duration(days: leadingDays));

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 18, 10, 12),
        child: Column(
          children: [
            Row(
              children: [
                for (var index = 0; index < weekdays.length; index++)
                  Expanded(
                    child: Text(
                      weekdays[index],
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: index == 5
                            ? const Color(0xFF4D9AC9)
                            : index == 6
                            ? const Color(0xFFE37770)
                            : AppColors.muted,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: 42,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                childAspectRatio: .70,
                crossAxisSpacing: 2,
                mainAxisSpacing: 3,
              ),
              itemBuilder: (context, index) {
                final date = startDate.add(Duration(days: index));
                final records = viewModel.recordsForDate(childId, date, kind);
                final isCurrentMonth = date.month == month.month;
                final now = DateTime.now();
                final isToday = _sameDay(now, date);
                return _CalendarDayCell(
                  date: date,
                  records: records,
                  isCurrentMonth: isCurrentMonth,
                  isToday: isToday,
                  categoryFor: viewModel.categoryById,
                  onTap: () => onDateTap(date),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}

class _CalendarDayCell extends StatelessWidget {
  const _CalendarDayCell({
    required this.date,
    required this.records,
    required this.isCurrentMonth,
    required this.isToday,
    required this.categoryFor,
    required this.onTap,
  });

  final DateTime date;
  final List<GrowthRecord> records;
  final bool isCurrentMonth;
  final bool isToday;
  final RecordCategory? Function(String id) categoryFor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final visible = records.take(6).toList();
    return Semantics(
      button: true,
      label: '${date.month}월 ${date.day}일, 기록 ${records.length}개',
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.fromLTRB(3, 4, 3, 3),
          decoration: BoxDecoration(
            color: isToday ? AppColors.skyPale : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: isToday
                ? Border.all(color: AppColors.sky, width: 1.5)
                : Border.all(color: Colors.transparent, width: 1.5),
          ),
          child: Column(
            children: [
              Text(
                '${date.day}',
                style: TextStyle(
                  color: isCurrentMonth
                      ? AppColors.ink
                      : const Color(0xFFC8C5BF),
                  fontSize: 12,
                  fontWeight: isToday ? FontWeight.w900 : FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Expanded(
                child: Align(
                  alignment: Alignment.topCenter,
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 1,
                    runSpacing: 1,
                    children: [
                      for (final record in visible)
                        _CalendarIcon(
                          icon: categoryFor(record.categoryId)?.icon ?? '•',
                        ),
                      if (records.length > visible.length)
                        Text(
                          '+${records.length - visible.length}',
                          style: const TextStyle(
                            fontSize: 8,
                            color: AppColors.muted,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CalendarIcon extends StatelessWidget {
  const _CalendarIcon({required this.icon});

  final String icon;

  @override
  Widget build(BuildContext context) {
    final isTextBadge = RegExp(r'^[A-Za-zㄱ-ㅎ]+$').hasMatch(icon);
    if (isTextBadge) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 1),
        decoration: BoxDecoration(
          color: AppColors.skyPale,
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(
          icon,
          style: const TextStyle(
            fontSize: 7,
            height: 1,
            fontWeight: FontWeight.w900,
            color: Color(0xFF2E7EAE),
          ),
        ),
      );
    }
    return Text(icon, style: const TextStyle(fontSize: 12, height: 1.05));
  }
}
