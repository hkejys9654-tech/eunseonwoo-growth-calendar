import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../data/local_app_store.dart';
import '../models/growth_models.dart';

class GrowthCalendarViewModel extends ChangeNotifier {
  GrowthCalendarViewModel(this._store);

  final AppStateStore _store;

  final List<ChildProfile> _children = [];
  final List<RecordCategory> _categories = [];
  final List<GrowthRecord> _records = [];

  String _activeChildId = 'eunwoo';
  DateTime _focusedMonth = DateTime(DateTime.now().year, DateTime.now().month);
  int _textScaleStep = 3;

  static const _textScaleFactors = <double>[0.82, 0.92, 1.0, 1.12, 1.25];

  List<ChildProfile> get children => List.unmodifiable(_children);
  List<GrowthRecord> get records => List.unmodifiable(_records);
  String get activeChildId => _activeChildId;
  DateTime get focusedMonth => _focusedMonth;
  int get textScaleStep => _textScaleStep;
  double get textScaleFactor => _textScaleFactors[_textScaleStep - 1];

  ChildProfile get activeChild => _children.firstWhere(
    (child) => child.id == _activeChildId,
    orElse: () => _children.first,
  );

  Future<void> load() async {
    final state = await _store.read();
    if (state == null) {
      _seedInitialState();
      await _persist();
      return;
    }

    try {
      _replaceState(state);
    } catch (_) {
      _seedInitialState();
      await _persist();
    }
  }

  void setActiveChild(String childId) {
    if (_activeChildId == childId) return;
    _activeChildId = childId;
    notifyListeners();
    unawaited(_persist());
  }

  void setTextScaleStep(int step) {
    final normalized = step < 1 ? 1 : (step > 5 ? 5 : step);
    if (_textScaleStep == normalized) return;
    _textScaleStep = normalized;
    notifyListeners();
    unawaited(_persist());
  }

  String exportBackupJson() {
    return const JsonEncoder.withIndent('  ').convert({
      'format': 'eunseonwoo-backup',
      'version': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'data': _stateSnapshot(),
    });
  }

  Future<void> restoreFromBackupJson(String raw) async {
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('올바른 은선우 백업 파일이 아닙니다.');
    }
    final format = decoded['format'];
    final source = decoded['data'];
    if (format != 'eunseonwoo-backup' || source is! Map<String, dynamic>) {
      throw const FormatException('올바른 은선우 백업 파일이 아닙니다.');
    }
    _replaceState(source);
    await _persist();
    notifyListeners();
  }

  void previousMonth() {
    _focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month - 1);
    notifyListeners();
  }

  void nextMonth() {
    _focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month + 1);
    notifyListeners();
  }

  void goToToday() {
    final now = DateTime.now();
    _focusedMonth = DateTime(now.year, now.month);
    notifyListeners();
  }

  List<RecordCategory> categoriesFor(String childId, CategoryKind kind) {
    final result =
        _categories
            .where(
              (category) =>
                  category.childId == childId && category.kind == kind,
            )
            .toList()
          ..sort((a, b) => a.order.compareTo(b.order));
    return result;
  }

  RecordCategory? categoryById(String categoryId) {
    for (final category in _categories) {
      if (category.id == categoryId) return category;
    }
    return null;
  }

  GrowthRecord? recordFor(String childId, DateTime date, String categoryId) {
    for (final record in _records) {
      if (record.childId == childId &&
          record.categoryId == categoryId &&
          _sameDay(record.date, date)) {
        return record;
      }
    }
    return null;
  }

  List<GrowthRecord> recordsForDate(
    String childId,
    DateTime date,
    CategoryKind kind,
  ) {
    final categoryIds = categoriesFor(
      childId,
      kind,
    ).map((item) => item.id).toSet();
    final result = _records
        .where(
          (record) =>
              record.childId == childId &&
              _sameDay(record.date, date) &&
              categoryIds.contains(record.categoryId),
        )
        .toList();
    result.sort((a, b) {
      final aOrder = categoryById(a.categoryId)?.order ?? 0;
      final bOrder = categoryById(b.categoryId)?.order ?? 0;
      return aOrder.compareTo(bOrder);
    });
    return result;
  }

  GrowthRecord ensureRecord(String childId, DateTime date, String categoryId) {
    final existing = recordFor(childId, date, categoryId);
    if (existing != null) return existing;
    final normalized = DateTime(date.year, date.month, date.day);
    final created = GrowthRecord(
      id: '${childId}_${dateKey(normalized)}_$categoryId',
      childId: childId,
      date: normalized,
      categoryId: categoryId,
    );
    _records.add(created);
    notifyListeners();
    unawaited(_persist());
    return created;
  }

  void updateRecord(
    String childId,
    DateTime date,
    String categoryId, {
    String? memo,
    bool? completed,
    String? numberValue,
    String? pages,
    String? bookName,
    String? workbook,
    Map<String, bool>? checklist,
  }) {
    final current = ensureRecord(childId, date, categoryId);
    final index = _records.indexWhere((record) => record.id == current.id);
    _records[index] = current.copyWith(
      memo: memo,
      completed: completed,
      numberValue: numberValue,
      pages: pages,
      bookName: bookName,
      workbook: workbook,
      checklist: checklist,
    );
    notifyListeners();
    unawaited(_persist());
  }

  void removeRecord(String childId, DateTime date, String categoryId) {
    _records.removeWhere(
      (record) =>
          record.childId == childId &&
          record.categoryId == categoryId &&
          _sameDay(record.date, date),
    );
    notifyListeners();
    unawaited(_persist());
  }

  void upsertCategory(RecordCategory category) {
    final index = _categories.indexWhere((item) => item.id == category.id);
    if (index == -1) {
      _categories.add(category);
    } else {
      _categories[index] = category;
    }
    notifyListeners();
    unawaited(_persist());
  }

  void deleteCategory(String categoryId) {
    _categories.removeWhere((category) => category.id == categoryId);
    _records.removeWhere((record) => record.categoryId == categoryId);
    notifyListeners();
    unawaited(_persist());
  }

  void reorderCategories(
    String childId,
    CategoryKind kind,
    int oldIndex,
    int newIndex,
  ) {
    final ordered = categoriesFor(childId, kind);
    final moved = ordered.removeAt(oldIndex);
    ordered.insert(newIndex, moved);
    for (var index = 0; index < ordered.length; index++) {
      final sourceIndex = _categories.indexWhere(
        (item) => item.id == ordered[index].id,
      );
      _categories[sourceIndex] = ordered[index].copyWith(order: index);
    }
    notifyListeners();
    unawaited(_persist());
  }

  Map<RecordCategory, int> monthlyStatistics(String childId, DateTime month) {
    final categories =
        _categories.where((item) => item.childId == childId).toList()
          ..sort((a, b) {
            final kindCompare = a.kind.index.compareTo(b.kind.index);
            return kindCompare != 0 ? kindCompare : a.order.compareTo(b.order);
          });
    return {
      for (final category in categories)
        category: _records.where((record) {
          return record.childId == childId &&
              record.categoryId == category.id &&
              record.date.year == month.year &&
              record.date.month == month.month;
        }).length,
    };
  }

  List<String> recentBooks(String childId) {
    final books = <String>[];
    final sorted =
        _records.where((record) => record.childId == childId).toList()
          ..sort((a, b) => b.date.compareTo(a.date));
    for (final record in sorted) {
      if (record.bookName.isNotEmpty && !books.contains(record.bookName)) {
        books.add(record.bookName);
      }
      if (books.length == 4) break;
    }
    return books.isEmpty ? ['수박 수영장', '강아지똥', '백희나 그림책'] : books;
  }

  static String dateKey(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  Map<String, dynamic> _stateSnapshot() => {
    'activeChildId': _activeChildId,
    'textScaleStep': _textScaleStep,
    'children': _children.map((item) => item.toJson()).toList(),
    'categories': _categories.map((item) => item.toJson()).toList(),
    'records': _records.map((item) => item.toJson()).toList(),
  };

  Future<void> _persist() => _store.write(_stateSnapshot());

  void _replaceState(Map<String, dynamic> state) {
    final nextChildren = (state['children'] as List<dynamic>)
        .map(
          (item) => ChildProfile.fromJson(
            Map<String, dynamic>.from(item as Map<dynamic, dynamic>),
          ),
        )
        .map(_correctKnownBirthday)
        .toList();
    if (nextChildren.isEmpty) {
      throw const FormatException('아이 정보가 없는 백업 파일입니다.');
    }

    final childIds = nextChildren.map((item) => item.id).toSet();
    final nextCategories = (state['categories'] as List<dynamic>)
        .map(
          (item) => RecordCategory.fromJson(
            Map<String, dynamic>.from(item as Map<dynamic, dynamic>),
          ),
        )
        .where((item) => childIds.contains(item.childId))
        .toList();
    final categoryIds = nextCategories.map((item) => item.id).toSet();
    final nextRecords = (state['records'] as List<dynamic>)
        .map(
          (item) => GrowthRecord.fromJson(
            Map<String, dynamic>.from(item as Map<dynamic, dynamic>),
          ),
        )
        .where(
          (item) =>
              childIds.contains(item.childId) &&
              categoryIds.contains(item.categoryId),
        )
        .toList();

    final requestedActiveId = state['activeChildId'] as String?;
    final requestedScale = (state['textScaleStep'] as num?)?.toInt() ?? 3;
    _children
      ..clear()
      ..addAll(nextChildren);
    _categories
      ..clear()
      ..addAll(nextCategories);
    _records
      ..clear()
      ..addAll(nextRecords);
    _activeChildId = childIds.contains(requestedActiveId)
        ? requestedActiveId!
        : nextChildren.first.id;
    _textScaleStep = requestedScale < 1
        ? 1
        : (requestedScale > 5 ? 5 : requestedScale);
  }

  ChildProfile _correctKnownBirthday(ChildProfile child) {
    final birthday = switch (child.id) {
      'eunwoo' => DateTime(2020, 3, 23),
      'seonwoo' => DateTime(2022, 8, 12),
      _ => child.birthday,
    };
    return ChildProfile(
      id: child.id,
      name: child.name,
      emoji: child.emoji,
      birthday: birthday,
    );
  }

  void _seedInitialState() {
    _children
      ..clear()
      ..addAll([
        ChildProfile(
          id: 'eunwoo',
          name: '은우',
          emoji: '👦',
          birthday: DateTime(2020, 3, 23),
        ),
        ChildProfile(
          id: 'seonwoo',
          name: '선우',
          emoji: '👶',
          birthday: DateTime(2022, 8, 12),
        ),
      ]);
    _categories.clear();
    for (final child in _children) {
      _categories.addAll(_defaultCategories(child.id));
    }
    _records
      ..clear()
      ..addAll(_demoRecords());
    _activeChildId = 'eunwoo';
    _textScaleStep = 3;
  }

  List<RecordCategory> _defaultCategories(String childId) {
    RecordCategory health(
      String slug,
      String title,
      String icon,
      int order, {
      bool number = false,
    }) => RecordCategory(
      id: '${childId}_health_$slug',
      childId: childId,
      kind: CategoryKind.health,
      title: title,
      icon: icon,
      order: order,
      isDefault: true,
      enableMemo: true,
      enableCompleted: true,
      enableNumber: number,
    );

    RecordCategory study(
      String slug,
      String title,
      String icon,
      int order, {
      bool pages = false,
      bool checklist = false,
    }) => RecordCategory(
      id: '${childId}_study_$slug',
      childId: childId,
      kind: CategoryKind.study,
      title: title,
      icon: icon,
      order: order,
      isDefault: true,
      enableMemo: true,
      enableCompleted: true,
      enablePages: pages,
      enableChecklist: checklist,
    );

    final result = <RecordCategory>[
      health('hospital', '병원', '🏥', 0),
      health('dentist', '치과', '🦷', 1),
      health('medicine', '약 복용', '💊', 2),
      health('bedwetting', '야뇨', '🌙', 3),
      study('book', '책읽기', '📖', 0),
      study('korean', '한글', 'ㄱㄴㄷ', 1, pages: true),
      study('math', '수학', '➗', 2, pages: true),
      study('english', '영어', 'ENG', 3, checklist: true),
      study('homework', '숙제', '📝', 4),
      study('piano', '피아노', '🎹', 5),
      study('exercise', '운동', '⚽', 6),
    ];

    if (childId == 'eunwoo') {
      result.addAll([
        RecordCategory(
          id: '${childId}_study_swim',
          childId: childId,
          kind: CategoryKind.study,
          title: '수영',
          icon: '🏊',
          order: 7,
          isDefault: false,
          enableMemo: true,
          enableCompleted: true,
        ),
        RecordCategory(
          id: '${childId}_health_temperature',
          childId: childId,
          kind: CategoryKind.health,
          title: '체온',
          icon: '🌡️',
          order: 4,
          isDefault: false,
          enableMemo: true,
          enableCompleted: true,
          enableNumber: true,
        ),
      ]);
    } else {
      result.addAll([
        RecordCategory(
          id: '${childId}_study_taekwondo',
          childId: childId,
          kind: CategoryKind.study,
          title: '태권도',
          icon: '🥋',
          order: 7,
          isDefault: false,
          enableMemo: true,
          enableCompleted: true,
        ),
        RecordCategory(
          id: '${childId}_health_vaccine',
          childId: childId,
          kind: CategoryKind.health,
          title: '예방접종',
          icon: '💉',
          order: 4,
          isDefault: false,
          enableMemo: true,
          enableCompleted: true,
        ),
      ]);
    }
    return result;
  }

  List<GrowthRecord> _demoRecords() {
    final now = DateTime.now();
    final lastDay = DateTime(now.year, now.month + 1, 0).day;
    DateTime day(int value) =>
        DateTime(now.year, now.month, value.clamp(1, lastDay));
    GrowthRecord record(
      String child,
      int dayNumber,
      String category, {
      String memo = '',
      String bookName = '',
      String workbook = '',
      String pages = '',
      String numberValue = '',
      Map<String, bool> checklist = const {},
    }) => GrowthRecord(
      id: '${child}_${dateKey(day(dayNumber))}_${child}_$category',
      childId: child,
      date: day(dayNumber),
      categoryId: '${child}_$category',
      memo: memo,
      completed: true,
      bookName: bookName,
      workbook: workbook,
      pages: pages,
      numberValue: numberValue,
      checklist: checklist,
    );

    return [
      record('eunwoo', 1, 'study_book', bookName: '수박 수영장'),
      record('eunwoo', 2, 'study_math', workbook: '기적의 계산법', pages: '24~25쪽'),
      record('eunwoo', 3, 'study_english', checklist: {'읽기': true, '듣기': true}),
      record('eunwoo', 4, 'study_exercise', memo: '축구 40분'),
      record('eunwoo', 5, 'health_hospital', memo: '소아과 정기 진료'),
      record('eunwoo', 6, 'health_medicine', memo: '저녁 식후'),
      record('eunwoo', 8, 'study_book', bookName: '강아지똥'),
      record('eunwoo', 8, 'study_math', workbook: '기적의 계산법', pages: '26~27쪽'),
      record('eunwoo', 9, 'health_bedwetting'),
      record('eunwoo', 10, 'study_homework', memo: '주말 일기'),
      record('eunwoo', 11, 'study_piano', memo: '바이엘 62번'),
      record('eunwoo', 13, 'study_exercise', memo: '줄넘기'),
      record('eunwoo', 14, 'study_math', workbook: '기적의 계산법', pages: '28쪽'),
      record('eunwoo', 15, 'study_book', bookName: '백희나 그림책'),
      record(
        'eunwoo',
        15,
        'study_english',
        checklist: {'읽기': true, '말하기': true},
      ),
      record('eunwoo', 16, 'study_swim', memo: '자유형 발차기'),
      record('eunwoo', 17, 'health_temperature', numberValue: '36.8'),
      record('seonwoo', 2, 'study_book', bookName: '달 샤베트'),
      record('seonwoo', 4, 'study_taekwondo', memo: '앞차기'),
      record('seonwoo', 7, 'health_vaccine', memo: '독감 예방접종'),
      record('seonwoo', 9, 'health_bedwetting'),
      record('seonwoo', 12, 'study_book', bookName: '알사탕'),
      record('seonwoo', 15, 'study_exercise', memo: '놀이터 달리기'),
    ];
  }
}
