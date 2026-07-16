import 'package:flutter/material.dart';

import 'data/local_app_store.dart';
import 'screens/growth_calendar_screen.dart';
import 'theme/app_theme.dart';
import 'viewmodels/growth_calendar_view_model.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final viewModel = GrowthCalendarViewModel(LocalAppStore());
  await viewModel.load();
  runApp(EunSeonWooApp(viewModel: viewModel));
}

class EunSeonWooApp extends StatelessWidget {
  const EunSeonWooApp({required this.viewModel, super.key});

  final GrowthCalendarViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '은선우 · 우리 아이 성장 캘린더',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: GrowthCalendarScreen(viewModel: viewModel),
    );
  }
}
