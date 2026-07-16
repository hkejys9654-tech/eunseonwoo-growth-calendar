import 'package:eunseonwoo/data/local_app_store.dart';
import 'package:eunseonwoo/main.dart';
import 'package:eunseonwoo/viewmodels/growth_calendar_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('달력 중심 홈과 주요 탭이 표시된다', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final viewModel = GrowthCalendarViewModel(LocalAppStore());
    await viewModel.load();
    await tester.binding.setSurfaceSize(const Size(430, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(EunSeonWooApp(viewModel: viewModel));
    await tester.pumpAndSettle();

    expect(find.text('은우'), findsOneWidget);
    expect(find.text('건강'), findsOneWidget);
    expect(find.text('학습'), findsOneWidget);
    expect(find.text('통계'), findsOneWidget);
    expect(find.text('설정'), findsOneWidget);
    expect(find.byTooltip('다음 달'), findsOneWidget);
    expect(find.byIcon(Icons.touch_app_rounded), findsOneWidget);

    await tester.tap(find.text('설정'));
    await tester.pumpAndSettle();
    expect(find.text('글씨 크기'), findsOneWidget);
    expect(find.text('데이터 내보내기'), findsOneWidget);
    expect(find.text('데이터 복구'), findsOneWidget);
  });
}
