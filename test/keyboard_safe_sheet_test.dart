import 'package:eunseonwoo/data/local_app_store.dart';
import 'package:eunseonwoo/models/growth_models.dart';
import 'package:eunseonwoo/screens/quick_record_sheet.dart';
import 'package:eunseonwoo/viewmodels/growth_calendar_view_model.dart';
import 'package:eunseonwoo/widgets/keyboard_safe_bottom_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const screenSize = Size(390, 844);
  const keyboardHeight = 340.0;

  testWidgets('Bottom Sheet가 키보드 위의 영역만 사용한다', (tester) async {
    const childKey = ValueKey('sheet-content');
    await tester.pumpWidget(
      const MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(
            size: screenSize,
            viewInsets: EdgeInsets.only(bottom: keyboardHeight),
          ),
          child: Scaffold(
            resizeToAvoidBottomInset: false,
            body: KeyboardSafeBottomSheet(
              child: SizedBox.expand(key: childKey),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final contentBottom = tester.getBottomRight(find.byKey(childKey)).dy;
    expect(
      contentBottom,
      lessThanOrEqualTo(screenSize.height - keyboardHeight),
    );
  });

  testWidgets('키보드 입력 중에는 항목 그리드를 접고 메모 필드를 보여준다', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final viewModel = GrowthCalendarViewModel(LocalAppStore());
    await viewModel.load();
    final date = DateTime(2026, 8, 5);
    viewModel.ensureRecord('eunwoo', date, 'eunwoo_health_medicine');

    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: const MediaQueryData(
            size: screenSize,
            viewInsets: EdgeInsets.only(bottom: keyboardHeight),
          ),
          child: child!,
        ),
        home: Scaffold(
          resizeToAvoidBottomInset: false,
          body: Builder(
            builder: (context) => FilledButton(
              onPressed: () => showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                builder: (_) => KeyboardSafeBottomSheet(
                  child: QuickRecordSheet(
                    viewModel: viewModel,
                    childId: 'eunwoo',
                    date: date,
                    kind: CategoryKind.health,
                  ),
                ),
              ),
              child: const Text('기록 열기'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('기록 열기'));
    await tester.pumpAndSettle();

    expect(find.text('입력 중 · 자동 저장'), findsOneWidget);
    expect(find.text('항목 추가·편집'), findsNothing);
    expect(find.byType(TextFormField), findsOneWidget);
    final fieldBottom = tester.getBottomRight(find.byType(TextFormField)).dy;
    expect(fieldBottom, lessThan(screenSize.height - keyboardHeight));
  });
}
