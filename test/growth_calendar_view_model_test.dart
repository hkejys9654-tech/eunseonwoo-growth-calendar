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
    await Future<void>.delayed(Duration.zero);

    expect(viewModel.recordFor('eunwoo', date, custom.id)?.numberValue, '800');
    expect(viewModel.recordFor('seonwoo', date, custom.id), isNull);

    final restored = GrowthCalendarViewModel(store);
    await restored.load();
    expect(restored.categoryById(custom.id)?.title, '수분섭취');
    expect(restored.recordFor('eunwoo', date, custom.id)?.memo, '물 잘 마심');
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
