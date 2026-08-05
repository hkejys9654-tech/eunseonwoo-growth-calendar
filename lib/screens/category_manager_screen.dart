import 'package:flutter/material.dart';

import '../models/growth_models.dart';
import '../theme/app_theme.dart';
import '../viewmodels/growth_calendar_view_model.dart';
import '../widgets/keyboard_safe_bottom_sheet.dart';

class CategoryManagerScreen extends StatelessWidget {
  const CategoryManagerScreen({
    required this.viewModel,
    required this.childId,
    required this.kind,
    super.key,
  });

  final GrowthCalendarViewModel viewModel;
  final String childId;
  final CategoryKind kind;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: viewModel,
      builder: (context, _) {
        final categories = viewModel.categoriesFor(childId, kind);
        final child = viewModel.children.firstWhere(
          (item) => item.id == childId,
        );
        return Scaffold(
          appBar: AppBar(
            backgroundColor: AppColors.ivory,
            title: Text(
              '${child.name} · ${kind == CategoryKind.health ? '건강' : '학습'} 항목',
            ),
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _openEditor(context, categories.length),
            icon: const Icon(Icons.add_rounded),
            label: const Text('새 항목'),
          ),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 90),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.skyPale,
                        borderRadius: BorderRadius.circular(19),
                      ),
                      child: const Row(
                        children: [
                          Icon(
                            Icons.drag_indicator_rounded,
                            color: Color(0xFF3E9BD2),
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              '손잡이를 길게 눌러 순서를 바꾸세요. 달력과 통계에도 바로 반영됩니다.',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: ReorderableListView.builder(
                        buildDefaultDragHandles: false,
                        itemCount: categories.length,
                        onReorderItem: (oldIndex, newIndex) =>
                            viewModel.reorderCategories(
                              childId,
                              kind,
                              oldIndex,
                              newIndex,
                            ),
                        proxyDecorator: (child, _, animation) => Material(
                          color: Colors.transparent,
                          elevation: 0,
                          child: ScaleTransition(
                            scale: Tween<double>(
                              begin: 1,
                              end: 1.02,
                            ).animate(animation),
                            child: child,
                          ),
                        ),
                        itemBuilder: (context, index) {
                          final category = categories[index];
                          return Padding(
                            key: ValueKey(category.id),
                            padding: const EdgeInsets.only(bottom: 10),
                            child: _CategoryCard(
                              category: category,
                              dragHandle: ReorderableDragStartListener(
                                index: index,
                                child: const Padding(
                                  padding: EdgeInsets.all(10),
                                  child: Icon(
                                    Icons.drag_indicator_rounded,
                                    color: AppColors.muted,
                                  ),
                                ),
                              ),
                              onEdit: () => _openEditor(
                                context,
                                categories.length,
                                category: category,
                              ),
                              onDelete: () => _confirmDelete(context, category),
                            ),
                          );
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

  Future<void> _openEditor(
    BuildContext context,
    int categoryCount, {
    RecordCategory? category,
  }) async {
    final result = await showModalBottomSheet<RecordCategory>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => KeyboardSafeBottomSheet(
        child: CategoryEditorSheet(
          childId: childId,
          kind: kind,
          nextOrder: categoryCount,
          category: category,
        ),
      ),
    );
    if (result != null) viewModel.upsertCategory(result);
  }

  Future<void> _confirmDelete(
    BuildContext context,
    RecordCategory category,
  ) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${category.icon} ${category.title} 삭제'),
        content: const Text('이 항목과 연결된 모든 기록이 함께 삭제됩니다.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('취소'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFD65C56),
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('삭제'),
          ),
        ],
      ),
    );
    if (shouldDelete == true) viewModel.deleteCategory(category.id);
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
    required this.category,
    required this.dragHandle,
    required this.onEdit,
    required this.onDelete,
  });

  final RecordCategory category;
  final Widget dragHandle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final options = <String>[
      if (category.enableMemo) '메모',
      if (category.enableCompleted) '완료',
      if (category.enableNumber) '숫자',
      if (category.enablePages) '진도',
      if (category.enableChecklist) '체크리스트',
    ];
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(13, 13, 8, 13),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: category.kind == CategoryKind.health
                    ? const Color(0xFFFFF0E8)
                    : AppColors.skyPale,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Text(category.icon, style: const TextStyle(fontSize: 24)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          category.title,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      if (!category.isDefault) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.greenPale,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            '직접 추가',
                            style: TextStyle(
                              color: Color(0xFF5B963A),
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    options.isEmpty ? '빠른 체크만 사용' : options.join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            PopupMenuButton<String>(
              tooltip: '항목 메뉴',
              onSelected: (value) => value == 'edit' ? onEdit() : onDelete(),
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'edit', child: Text('수정')),
                PopupMenuItem(value: 'delete', child: Text('삭제')),
              ],
            ),
            dragHandle,
          ],
        ),
      ),
    );
  }
}

class CategoryEditorSheet extends StatefulWidget {
  const CategoryEditorSheet({
    required this.childId,
    required this.kind,
    required this.nextOrder,
    this.category,
    super.key,
  });

  final String childId;
  final CategoryKind kind;
  final int nextOrder;
  final RecordCategory? category;

  @override
  State<CategoryEditorSheet> createState() => _CategoryEditorSheetState();
}

class _CategoryEditorSheetState extends State<CategoryEditorSheet> {
  late final TextEditingController _titleController;
  late String _icon;
  late bool _memo;
  late bool _completed;
  late bool _number;
  late bool _pages;
  late bool _checklist;

  static const healthIcons = [
    '🏥',
    '🦷',
    '💊',
    '🌙',
    '🤒',
    '🌡️',
    '🤧',
    '😷',
    '💉',
    '🩺',
    '🤢',
    '🚽',
    '📏',
    '⚖️',
    '💧',
    '💤',
  ];
  static const studyIcons = [
    '📖',
    'ㄱㄴㄷ',
    '➗',
    'ENG',
    '📝',
    '🎹',
    '⚽',
    '🎨',
    '🏊',
    '🥋',
    '🎻',
    '💻',
    '🙏',
    '🎤',
    '🎭',
    '🧩',
  ];

  @override
  void initState() {
    super.initState();
    final category = widget.category;
    _titleController = TextEditingController(text: category?.title ?? '');
    _icon =
        category?.icon ?? (widget.kind == CategoryKind.health ? '🤒' : '🎨');
    _memo = category?.enableMemo ?? true;
    _completed = category?.enableCompleted ?? true;
    _number = category?.enableNumber ?? false;
    _pages = category?.enablePages ?? false;
    _checklist = category?.enableChecklist ?? false;
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final icons = widget.kind == CategoryKind.health ? healthIcons : studyIcons;
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: .88,
      minChildSize: .62,
      maxChildSize: .96,
      builder: (context, controller) => ListView(
        controller: controller,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          Text(
            widget.category == null ? '새 항목 만들기' : '항목 수정',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 6),
          const Text(
            '아이콘 하나만 달력에 표시되어 한눈에 볼 수 있어요.',
            style: TextStyle(color: AppColors.muted),
          ),
          const SizedBox(height: 22),
          TextField(
            controller: _titleController,
            autofocus: widget.category == null,
            scrollPadding: const EdgeInsets.fromLTRB(20, 20, 20, 140),
            onTapOutside: (_) => FocusScope.of(context).unfocus(),
            decoration: const InputDecoration(
              labelText: '항목 이름',
              hintText: '예: 체온, 수영',
            ),
          ),
          const SizedBox(height: 18),
          const Text('아이콘 선택', style: TextStyle(fontWeight: FontWeight.w900)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final icon in icons)
                InkWell(
                  borderRadius: BorderRadius.circular(13),
                  onTap: () => setState(() => _icon = icon),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    width: 48,
                    height: 48,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: _icon == icon
                          ? AppColors.skyPale
                          : const Color(0xFFF8F6F1),
                      borderRadius: BorderRadius.circular(13),
                      border: Border.all(
                        color: _icon == icon ? AppColors.sky : AppColors.line,
                        width: _icon == icon ? 2 : 1,
                      ),
                    ),
                    child: Text(icon, style: const TextStyle(fontSize: 21)),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 20),
          const Text('입력 방식', style: TextStyle(fontWeight: FontWeight.w900)),
          const SizedBox(height: 8),
          _OptionSwitch(
            title: '메모',
            subtitle: '짧은 설명이나 내용을 입력해요',
            value: _memo,
            onChanged: (value) => setState(() => _memo = value),
          ),
          _OptionSwitch(
            title: '완료 체크',
            subtitle: '했어요/안 했어요를 체크해요',
            value: _completed,
            onChanged: (value) => setState(() => _completed = value),
          ),
          if (widget.kind == CategoryKind.health)
            _OptionSwitch(
              title: '숫자 입력',
              subtitle: '체온, 키, 몸무게처럼 숫자를 기록해요',
              value: _number,
              onChanged: (value) => setState(() => _number = value),
            ),
          if (widget.kind == CategoryKind.study) ...[
            _OptionSwitch(
              title: '페이지·진도 입력',
              subtitle: '오늘 공부한 범위를 입력해요',
              value: _pages,
              onChanged: (value) => setState(() => _pages = value),
            ),
            _OptionSwitch(
              title: '체크리스트',
              subtitle: '여러 활동을 빠르게 체크해요',
              value: _checklist,
              onChanged: (value) => setState(() => _checklist = value),
            ),
          ],
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.check_rounded),
            label: const Text('저장'),
          ),
        ],
      ),
    );
  }

  void _save() {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('항목 이름을 입력해 주세요.')));
      return;
    }
    final current = widget.category;
    Navigator.pop(
      context,
      RecordCategory(
        id:
            current?.id ??
            '${widget.childId}_${widget.kind.name}_${DateTime.now().microsecondsSinceEpoch}',
        childId: widget.childId,
        kind: widget.kind,
        title: title,
        icon: _icon,
        order: current?.order ?? widget.nextOrder,
        isDefault: current?.isDefault ?? false,
        enableMemo: _memo,
        enableCompleted: _completed,
        enableNumber: widget.kind == CategoryKind.health && _number,
        enablePages: widget.kind == CategoryKind.study && _pages,
        enableChecklist: widget.kind == CategoryKind.study && _checklist,
      ),
    );
  }
}

class _OptionSwitch extends StatelessWidget {
  const _OptionSwitch({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
      value: value,
      activeTrackColor: AppColors.green,
      onChanged: onChanged,
    );
  }
}
