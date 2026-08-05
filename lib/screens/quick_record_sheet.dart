import 'package:flutter/material.dart';

import '../models/growth_models.dart';
import '../theme/app_theme.dart';
import '../viewmodels/growth_calendar_view_model.dart';
import 'category_manager_screen.dart';

class QuickRecordSheet extends StatefulWidget {
  const QuickRecordSheet({
    required this.viewModel,
    required this.childId,
    required this.date,
    required this.kind,
    super.key,
  });

  final GrowthCalendarViewModel viewModel;
  final String childId;
  final DateTime date;
  final CategoryKind kind;

  @override
  State<QuickRecordSheet> createState() => _QuickRecordSheetState();
}

class _QuickRecordSheetState extends State<QuickRecordSheet> {
  String? _selectedCategoryId;

  @override
  void initState() {
    super.initState();
    final existing = widget.viewModel.recordsForDate(
      widget.childId,
      widget.date,
      widget.kind,
    );
    if (existing.isNotEmpty) _selectedCategoryId = existing.first.categoryId;
  }

  @override
  Widget build(BuildContext context) {
    final categories = widget.viewModel.categoriesFor(
      widget.childId,
      widget.kind,
    );
    final selected = _selectedCategoryId == null
        ? null
        : widget.viewModel.categoryById(_selectedCategoryId!);
    final record = selected == null
        ? null
        : widget.viewModel.recordFor(widget.childId, widget.date, selected.id);
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: .9,
      minChildSize: .58,
      maxChildSize: .96,
      builder: (context, controller) {
        return ListView(
          controller: controller,
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _dateLabel(widget.date),
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 4),
                      if (keyboardOpen)
                        const Text(
                          '입력 중 · 자동 저장',
                          style: TextStyle(
                            color: Color(0xFF5B963A),
                            fontWeight: FontWeight.w800,
                          ),
                        )
                      else
                        Text(
                          '${widget.kind == CategoryKind.health ? '건강' : '학습'} 기록 · 탭하면 바로 저장돼요',
                          style: const TextStyle(
                            color: AppColors.muted,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: '닫기',
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            if (!keyboardOpen) ...[
              const SizedBox(height: 18),
              LayoutBuilder(
                builder: (context, constraints) {
                  final columns = constraints.maxWidth >= 520 ? 5 : 4;
                  return GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: columns,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                    childAspectRatio: .92,
                    children: [
                      for (final category in categories)
                        _QuickCategoryTile(
                          category: category,
                          isSelected: category.id == _selectedCategoryId,
                          isRecorded:
                              widget.viewModel.recordFor(
                                widget.childId,
                                widget.date,
                                category.id,
                              ) !=
                              null,
                          onTap: () {
                            widget.viewModel.ensureRecord(
                              widget.childId,
                              widget.date,
                              category.id,
                            );
                            setState(() => _selectedCategoryId = category.id);
                          },
                        ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => CategoryManagerScreen(
                          viewModel: widget.viewModel,
                          childId: widget.childId,
                          kind: widget.kind,
                        ),
                      ),
                    );
                    if (mounted) setState(() {});
                  },
                  icon: const Icon(Icons.tune_rounded, size: 19),
                  label: const Text('항목 추가·편집'),
                ),
              ),
            ],
            const SizedBox(height: 8),
            if (selected == null)
              const _EmptySelection()
            else
              _RecordEditor(
                key: ValueKey(selected.id),
                viewModel: widget.viewModel,
                childId: widget.childId,
                date: widget.date,
                category: selected,
                record: record,
                onChanged: () => setState(() {}),
              ),
          ],
        );
      },
    );
  }

  String _dateLabel(DateTime date) {
    const weekdays = ['월', '화', '수', '목', '금', '토', '일'];
    return '${date.month}월 ${date.day}일 ${weekdays[date.weekday - 1]}요일';
  }
}

class _QuickCategoryTile extends StatelessWidget {
  const _QuickCategoryTile({
    required this.category,
    required this.isSelected,
    required this.isRecorded,
    required this.onTap,
  });

  final RecordCategory category;
  final bool isSelected;
  final bool isRecorded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(17),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 170),
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.skyPale
              : isRecorded
              ? AppColors.greenPale
              : const Color(0xFFF8F6F1),
          borderRadius: BorderRadius.circular(17),
          border: Border.all(
            color: isSelected
                ? AppColors.sky
                : isRecorded
                ? AppColors.green
                : AppColors.line,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Stack(
          children: [
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(category.icon, style: const TextStyle(fontSize: 23)),
                  const SizedBox(height: 4),
                  Text(
                    category.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            if (isRecorded)
              const Positioned(
                right: 1,
                top: 0,
                child: Icon(
                  Icons.check_circle_rounded,
                  color: AppColors.green,
                  size: 17,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _EmptySelection extends StatelessWidget {
  const _EmptySelection();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 26),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F6F1),
        borderRadius: BorderRadius.circular(22),
      ),
      child: const Column(
        children: [
          Text('👆', style: TextStyle(fontSize: 32)),
          SizedBox(height: 8),
          Text(
            '기록할 항목을 선택해 주세요',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          SizedBox(height: 3),
          Text(
            '한 번 탭하면 달력에 바로 표시됩니다.',
            style: TextStyle(color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}

class _RecordEditor extends StatelessWidget {
  const _RecordEditor({
    required this.viewModel,
    required this.childId,
    required this.date,
    required this.category,
    required this.record,
    required this.onChanged,
    super.key,
  });

  final GrowthCalendarViewModel viewModel;
  final String childId;
  final DateTime date;
  final RecordCategory category;
  final GrowthRecord? record;
  final VoidCallback onChanged;

  static const _fieldScrollPadding = EdgeInsets.fromLTRB(20, 20, 20, 140);

  @override
  Widget build(BuildContext context) {
    if (record == null) {
      return Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: const Color(0xFFF8F6F1),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.line),
        ),
        child: Row(
          children: [
            Text(category.icon, style: const TextStyle(fontSize: 28)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    category.title,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const Text(
                    '달력 표시가 꺼져 있어요',
                    style: TextStyle(color: AppColors.muted),
                  ),
                ],
              ),
            ),
            Switch(
              value: false,
              onChanged: (_) {
                viewModel.ensureRecord(childId, date, category.id);
                onChanged();
              },
            ),
          ],
        ),
      );
    }
    final current = record!;
    final isBook = category.title == '책읽기';
    final isWorkbook = category.title == '한글' || category.title == '수학';
    final checklistLabels = category.title == '영어'
        ? ['읽기', '쓰기', '듣기', '말하기']
        : ['준비', '연습', '복습', '완료'];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.skyPale,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    category.icon,
                    style: const TextStyle(fontSize: 23),
                  ),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Text(
                    category.title,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                Switch(
                  value: record != null,
                  activeTrackColor: AppColors.green,
                  onChanged: (value) {
                    if (value) {
                      viewModel.ensureRecord(childId, date, category.id);
                    } else {
                      viewModel.removeRecord(childId, date, category.id);
                    }
                    onChanged();
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (isBook) ...[
              const _FieldLabel('최근 읽은 책'),
              Wrap(
                spacing: 7,
                runSpacing: 7,
                children: [
                  for (final book in viewModel.recentBooks(childId))
                    ChoiceChip(
                      label: Text(book),
                      selected: current.bookName == book,
                      onSelected: (_) {
                        viewModel.updateRecord(
                          childId,
                          date,
                          category.id,
                          bookName: book,
                        );
                        onChanged();
                      },
                    ),
                ],
              ),
              const SizedBox(height: 14),
              TextFormField(
                key: ValueKey('${current.id}_book'),
                initialValue: current.bookName,
                scrollPadding: _fieldScrollPadding,
                onTapOutside: (_) => FocusScope.of(context).unfocus(),
                decoration: const InputDecoration(labelText: '새 책 이름'),
                textInputAction: TextInputAction.next,
                onChanged: (value) => viewModel.updateRecord(
                  childId,
                  date,
                  category.id,
                  bookName: value,
                ),
              ),
              const SizedBox(height: 13),
            ],
            if (isWorkbook) ...[
              TextFormField(
                key: ValueKey('${current.id}_workbook'),
                initialValue: current.workbook,
                scrollPadding: _fieldScrollPadding,
                onTapOutside: (_) => FocusScope.of(context).unfocus(),
                decoration: const InputDecoration(labelText: '문제집 이름'),
                textInputAction: TextInputAction.next,
                onChanged: (value) => viewModel.updateRecord(
                  childId,
                  date,
                  category.id,
                  workbook: value,
                ),
              ),
              const SizedBox(height: 13),
            ],
            if (category.enablePages) ...[
              TextFormField(
                key: ValueKey('${current.id}_pages'),
                initialValue: current.pages,
                scrollPadding: _fieldScrollPadding,
                onTapOutside: (_) => FocusScope.of(context).unfocus(),
                decoration: const InputDecoration(
                  labelText: '오늘 진도',
                  hintText: '예: 24~25쪽',
                ),
                onChanged: (value) => viewModel.updateRecord(
                  childId,
                  date,
                  category.id,
                  pages: value,
                ),
              ),
              const SizedBox(height: 13),
            ],
            if (category.enableNumber) ...[
              TextFormField(
                key: ValueKey('${current.id}_number'),
                initialValue: current.numberValue,
                scrollPadding: _fieldScrollPadding,
                onTapOutside: (_) => FocusScope.of(context).unfocus(),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: '${category.title} 숫자',
                  hintText: category.title == '체온' ? '예: 36.8℃' : '숫자를 입력하세요',
                ),
                onChanged: (value) => viewModel.updateRecord(
                  childId,
                  date,
                  category.id,
                  numberValue: value,
                ),
              ),
              const SizedBox(height: 13),
            ],
            if (category.enableChecklist) ...[
              const _FieldLabel('오늘 한 활동'),
              Wrap(
                spacing: 7,
                runSpacing: 7,
                children: [
                  for (final label in checklistLabels)
                    FilterChip(
                      label: Text(label),
                      selected: current.checklist[label] ?? false,
                      selectedColor: AppColors.greenPale,
                      checkmarkColor: const Color(0xFF68A449),
                      onSelected: (value) {
                        final next = Map<String, bool>.from(current.checklist)
                          ..[label] = value;
                        viewModel.updateRecord(
                          childId,
                          date,
                          category.id,
                          checklist: next,
                        );
                        onChanged();
                      },
                    ),
                ],
              ),
              const SizedBox(height: 13),
            ],
            if (category.enableMemo) ...[
              TextFormField(
                key: ValueKey('${current.id}_memo'),
                initialValue: current.memo,
                scrollPadding: _fieldScrollPadding,
                onTapOutside: (_) => FocusScope.of(context).unfocus(),
                minLines: 1,
                maxLines: 3,
                textInputAction: TextInputAction.done,
                decoration: InputDecoration(
                  labelText: isBook ? '메모' : _memoLabel(category.title),
                  hintText: '간단히 남겨 주세요 (선택)',
                ),
                onChanged: (value) => viewModel.updateRecord(
                  childId,
                  date,
                  category.id,
                  memo: value,
                ),
              ),
              const SizedBox(height: 8),
            ],
            if (category.enableCompleted)
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                activeColor: AppColors.green,
                title: const Text(
                  '완료',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
                value: current.completed,
                onChanged: (value) {
                  viewModel.updateRecord(
                    childId,
                    date,
                    category.id,
                    completed: value ?? false,
                  );
                  onChanged();
                },
              ),
            const Divider(height: 24),
            const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.cloud_done_rounded,
                  size: 17,
                  color: Color(0xFF6EAD4B),
                ),
                SizedBox(width: 6),
                Text(
                  '모든 변경사항이 자동 저장됩니다',
                  style: TextStyle(
                    color: AppColors.muted,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _memoLabel(String title) {
    switch (title) {
      case '숙제':
        return '숙제 내용';
      case '피아노':
        return '연습곡 또는 연습 내용';
      case '운동':
        return '운동 종류';
      default:
        return '메모';
    }
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(label, style: const TextStyle(fontWeight: FontWeight.w800)),
    );
  }
}
