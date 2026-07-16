import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../viewmodels/growth_calendar_view_model.dart';
import '../widgets/calendar_month.dart';

class StatisticsPanel extends StatelessWidget {
  const StatisticsPanel({
    required this.viewModel,
    required this.childId,
    super.key,
  });

  final GrowthCalendarViewModel viewModel;
  final String childId;

  @override
  Widget build(BuildContext context) {
    final month = viewModel.focusedMonth;
    final statistics = viewModel.monthlyStatistics(childId, month);
    final totalDays = viewModel.records
        .where(
          (record) =>
              record.childId == childId &&
              record.date.year == month.year &&
              record.date.month == month.month,
        )
        .map((record) => GrowthCalendarViewModel.dateKey(record.date))
        .toSet()
        .length;
    final activeCount = statistics.values.where((value) => value > 0).length;

    return Column(
      children: [
        MonthNavigator(
          month: month,
          onPrevious: viewModel.previousMonth,
          onNext: viewModel.nextMonth,
          onToday: viewModel.goToToday,
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF73BCE7), Color(0xFF96D4D0)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(26),
          ),
          child: Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '이번 달 성장 발자국',
                      style: TextStyle(
                        color: Colors.white70,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      '매일의 작은 기록이\n큰 성장을 만들어요.',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        height: 1.28,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                children: [
                  Text(
                    '$totalDays',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 42,
                      height: 1,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const Text('기록한 날', style: TextStyle(color: Colors.white)),
                  const SizedBox(height: 8),
                  Text(
                    '$activeCount개 활동',
                    style: const TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 1.75,
          children: [
            for (final entry in statistics.entries)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: entry.value > 0
                      ? Colors.white
                      : const Color(0xFFF8F5EF),
                  borderRadius: BorderRadius.circular(19),
                  border: Border.all(color: AppColors.line),
                ),
                child: Row(
                  children: [
                    Text(entry.key.icon, style: const TextStyle(fontSize: 22)),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            entry.key.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            '${entry.value}${entry.key.kind.name == 'health' ? '회' : '일'}',
                            style: TextStyle(
                              color: entry.value > 0
                                  ? const Color(0xFF2F8DBF)
                                  : AppColors.muted,
                              fontSize: 17,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
        const SizedBox(height: 30),
      ],
    );
  }
}
