import 'package:eunseonwoo/data/local_app_store.dart';
import 'package:eunseonwoo/models/growth_models.dart';
import 'package:eunseonwoo/viewmodels/growth_calendar_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('아이별 기록과 사용자 항목을 독립적으로 저장한다', () async {
    final store = _MemoryStore();
    final viewModel = GrowthCalendarViewModel(store);
    await viewModel.load();

    const custom = RecordCategory(
      id: 'eunwoo_health_water',
      childId: 'eunwoo',
      kind: CategoryKind.health,
      title: '수분섭취',
      icon: '💧',
      order: 99,
      isDefault: false,
      enableMemo: true,
      enableCompleted: true,
      enableNumber: true,
    );
    viewModel.upsertCategory(custom);
    final date = DateTime(2026, 7, 17);
    viewModel.updateRecord(
      'eunwoo',
      date,
      custom.id,
      numberValue: '800',
      memo: '물 잘 마심',
    );
    viewModel.setTextScaleStep(5);
    await Future<void>.delayed(Duration.zero);

    expect(viewModel.recordFor('eunwoo', date, custom.id)?.numberValue, '800');
    expect(viewModel.recordFor('seonwoo', date, custom.id), isNull);

    final legacyChildren = store.state!['children'] as List<dynamic>;
    (legacyChildren[0] as Map<String, dynamic>)['birthday'] =
        '2018-04-12T00:00:00.000';
    (legacyChildren[1] as Map<String, dynamic>)['birthday'] =
        '2021-09-03T00:00:00.000';

    final restored = GrowthCalendarViewModel(store);
    await restored.load();
    expect(restored.categoryById(custom.id)?.title, '수분섭취');
    expect(restored.recordFor('eunwoo', date, custom.id)?.memo, '물 잘 마심');
    expect(restored.textScaleStep, 5);
    expect(restored.children[0].birthday, DateTime(2020, 3, 23));
    expect(restored.children[1].birthday, DateTime(2022, 8, 12));

    final backup = viewModel.exportBackupJson();
    final backupTarget = GrowthCalendarViewModel(_MemoryStore());
    await backupTarget.load();
    await backupTarget.restoreFromBackupJson(backup);
    expect(backupTarget.textScaleStep, 5);
    expect(
      backupTarget.recordFor('eunwoo', date, custom.id)?.numberValue,
      '800',
    );
  });

  test('잘못된 백업 파일은 거부한다', () async {
    final viewModel = GrowthCalendarViewModel(_MemoryStore());
    await viewModel.load();

    expect(
      () => viewModel.restoreFromBackupJson('{"wrong": true}'),
      throwsA(isA<FormatException>()),
    );
  });
}

class _MemoryStore implements AppStateStore {
  Map<String, dynamic>? state;

  @override
  Future<Map<String, dynamic>?> read() async => state;

  @override
  Future<void> write(Map<String, dynamic> state) async {
    this.state = state;
  }
}
