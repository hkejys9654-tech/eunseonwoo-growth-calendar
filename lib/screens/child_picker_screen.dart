import 'package:flutter/material.dart';

import '../models/growth_models.dart';
import '../theme/app_theme.dart';
import '../viewmodels/growth_calendar_view_model.dart';

class ChildPickerScreen extends StatelessWidget {
  const ChildPickerScreen({required this.viewModel, super.key});

  final GrowthCalendarViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(22, 10, 22, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: IconButton(
                      tooltip: '달력으로 돌아가기',
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back_rounded),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text('은선우', style: Theme.of(context).textTheme.headlineLarge),
                  const SizedBox(height: 6),
                  Text(
                    '우리 아이 성장 캘린더',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppColors.muted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 34),
                  Text(
                    '누구의 하루를 기록할까요?',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: ListView.separated(
                      itemCount: viewModel.children.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 14),
                      itemBuilder: (context, index) {
                        final child = viewModel.children[index];
                        return _ChildCard(
                          child: child,
                          isActive: viewModel.activeChildId == child.id,
                          onTap: () {
                            viewModel.setActiveChild(child.id);
                            Navigator.pop(context);
                          },
                        );
                      },
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: AppColors.skyPale,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.lock_outline_rounded,
                          color: Color(0xFF3E9BD2),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            '아이별 항목과 기록은 완전히 독립적으로 저장돼요.',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ChildCard extends StatelessWidget {
  const _ChildCard({
    required this.child,
    required this.isActive,
    required this.onTap,
  });

  final ChildProfile child;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    var age = now.year - child.birthday.year;
    final birthdayPassed =
        now.month > child.birthday.month ||
        (now.month == child.birthday.month && now.day >= child.birthday.day);
    if (!birthdayPassed) age -= 1;
    return Card(
      color: isActive ? AppColors.skyPale : AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(26),
        side: BorderSide(
          color: isActive ? AppColors.sky : AppColors.line,
          width: isActive ? 2 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(26),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Row(
            children: [
              Container(
                width: 68,
                height: 68,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Text(child.emoji, style: const TextStyle(fontSize: 36)),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      child.name,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${child.birthday.year}.${child.birthday.month.toString().padLeft(2, '0')}.${child.birthday.day.toString().padLeft(2, '0')} · $age세',
                      style: const TextStyle(color: AppColors.muted),
                    ),
                  ],
                ),
              ),
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: isActive ? AppColors.green : AppColors.skyPale,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isActive ? Icons.check_rounded : Icons.chevron_right_rounded,
                  color: isActive ? Colors.white : const Color(0xFF3E9BD2),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
