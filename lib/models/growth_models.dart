enum CategoryKind { health, study }

class ChildProfile {
  const ChildProfile({
    required this.id,
    required this.name,
    required this.emoji,
    required this.birthday,
  });

  final String id;
  final String name;
  final String emoji;
  final DateTime birthday;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'emoji': emoji,
    'birthday': birthday.toIso8601String(),
  };

  factory ChildProfile.fromJson(Map<String, dynamic> json) => ChildProfile(
    id: json['id'] as String,
    name: json['name'] as String,
    emoji: json['emoji'] as String,
    birthday: DateTime.parse(json['birthday'] as String),
  );
}

class RecordCategory {
  const RecordCategory({
    required this.id,
    required this.childId,
    required this.kind,
    required this.title,
    required this.icon,
    required this.order,
    required this.isDefault,
    this.enableMemo = true,
    this.enableCompleted = true,
    this.enableNumber = false,
    this.enablePages = false,
    this.enableChecklist = false,
  });

  final String id;
  final String childId;
  final CategoryKind kind;
  final String title;
  final String icon;
  final int order;
  final bool isDefault;
  final bool enableMemo;
  final bool enableCompleted;
  final bool enableNumber;
  final bool enablePages;
  final bool enableChecklist;

  RecordCategory copyWith({
    String? title,
    String? icon,
    int? order,
    bool? enableMemo,
    bool? enableCompleted,
    bool? enableNumber,
    bool? enablePages,
    bool? enableChecklist,
  }) => RecordCategory(
    id: id,
    childId: childId,
    kind: kind,
    title: title ?? this.title,
    icon: icon ?? this.icon,
    order: order ?? this.order,
    isDefault: isDefault,
    enableMemo: enableMemo ?? this.enableMemo,
    enableCompleted: enableCompleted ?? this.enableCompleted,
    enableNumber: enableNumber ?? this.enableNumber,
    enablePages: enablePages ?? this.enablePages,
    enableChecklist: enableChecklist ?? this.enableChecklist,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'childId': childId,
    'kind': kind.name,
    'title': title,
    'icon': icon,
    'order': order,
    'isDefault': isDefault,
    'enableMemo': enableMemo,
    'enableCompleted': enableCompleted,
    'enableNumber': enableNumber,
    'enablePages': enablePages,
    'enableChecklist': enableChecklist,
  };

  factory RecordCategory.fromJson(Map<String, dynamic> json) => RecordCategory(
    id: json['id'] as String,
    childId: json['childId'] as String,
    kind: CategoryKind.values.byName(json['kind'] as String),
    title: json['title'] as String,
    icon: json['icon'] as String,
    order: json['order'] as int,
    isDefault: json['isDefault'] as bool? ?? false,
    enableMemo: json['enableMemo'] as bool? ?? true,
    enableCompleted: json['enableCompleted'] as bool? ?? true,
    enableNumber: json['enableNumber'] as bool? ?? false,
    enablePages: json['enablePages'] as bool? ?? false,
    enableChecklist: json['enableChecklist'] as bool? ?? false,
  );
}

class GrowthRecord {
  const GrowthRecord({
    required this.id,
    required this.childId,
    required this.date,
    required this.categoryId,
    this.memo = '',
    this.completed = true,
    this.numberValue = '',
    this.pages = '',
    this.bookName = '',
    this.workbook = '',
    this.checklist = const <String, bool>{},
  });

  final String id;
  final String childId;
  final DateTime date;
  final String categoryId;
  final String memo;
  final bool completed;
  final String numberValue;
  final String pages;
  final String bookName;
  final String workbook;
  final Map<String, bool> checklist;

  GrowthRecord copyWith({
    String? memo,
    bool? completed,
    String? numberValue,
    String? pages,
    String? bookName,
    String? workbook,
    Map<String, bool>? checklist,
  }) => GrowthRecord(
    id: id,
    childId: childId,
    date: date,
    categoryId: categoryId,
    memo: memo ?? this.memo,
    completed: completed ?? this.completed,
    numberValue: numberValue ?? this.numberValue,
    pages: pages ?? this.pages,
    bookName: bookName ?? this.bookName,
    workbook: workbook ?? this.workbook,
    checklist: checklist ?? this.checklist,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'childId': childId,
    'date': date.toIso8601String(),
    'categoryId': categoryId,
    'memo': memo,
    'completed': completed,
    'numberValue': numberValue,
    'pages': pages,
    'bookName': bookName,
    'workbook': workbook,
    'checklist': checklist,
  };

  factory GrowthRecord.fromJson(Map<String, dynamic> json) => GrowthRecord(
    id: json['id'] as String,
    childId: json['childId'] as String,
    date: DateTime.parse(json['date'] as String),
    categoryId: json['categoryId'] as String,
    memo: json['memo'] as String? ?? '',
    completed: json['completed'] as bool? ?? true,
    numberValue: json['numberValue'] as String? ?? '',
    pages: json['pages'] as String? ?? '',
    bookName: json['bookName'] as String? ?? '',
    workbook: json['workbook'] as String? ?? '',
    checklist: (json['checklist'] as Map<String, dynamic>? ?? {}).map(
      (key, value) => MapEntry(key, value as bool),
    ),
  );
}
