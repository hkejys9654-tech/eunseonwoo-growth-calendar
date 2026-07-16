import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../viewmodels/growth_calendar_view_model.dart';

class SettingsPanel extends StatelessWidget {
  const SettingsPanel({required this.viewModel, super.key});

  final GrowthCalendarViewModel viewModel;

  static const scaleLabels = ['아주 작게', '작게', '보통', '크게', '아주 크게'];
  static const scalePercents = ['82%', '92%', '100%', '112%', '125%'];

  @override
  Widget build(BuildContext context) {
    final step = viewModel.textScaleStep;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('설정', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 5),
        const Text(
          '보기 편한 글씨 크기를 고르고 소중한 기록을 안전하게 보관하세요.',
          style: TextStyle(color: AppColors.muted, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 20),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const _SettingsIcon(
                      icon: Icons.text_fields_rounded,
                      color: Color(0xFF3E9BD2),
                      background: AppColors.skyPale,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '글씨 크기',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          Text(
                            '${scaleLabels[step - 1]} · ${scalePercents[step - 1]}',
                            style: const TextStyle(
                              color: Color(0xFF2F8DBF),
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    for (var index = 1; index <= 5; index++) ...[
                      if (index > 1) const SizedBox(width: 6),
                      Expanded(
                        child: Semantics(
                          button: true,
                          selected: step == index,
                          label:
                              '${scaleLabels[index - 1]} ${scalePercents[index - 1]}',
                          child: InkWell(
                            borderRadius: BorderRadius.circular(15),
                            onTap: () => viewModel.setTextScaleStep(index),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 160),
                              height: 52,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: step == index
                                    ? const Color(0xFF3E9BD2)
                                    : const Color(0xFFF8F6F1),
                                borderRadius: BorderRadius.circular(15),
                                border: Border.all(
                                  color: step == index
                                      ? AppColors.sky
                                      : AppColors.line,
                                ),
                              ),
                              child: Text(
                                '$index',
                                style: TextStyle(
                                  color: step == index
                                      ? Colors.white
                                      : AppColors.ink,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 9),
                const Row(
                  children: [
                    Text(
                      '작게',
                      style: TextStyle(color: AppColors.muted, fontSize: 11),
                    ),
                    Spacer(),
                    Text(
                      '현재 기본 크기: 3단계',
                      style: TextStyle(color: AppColors.muted, fontSize: 11),
                    ),
                    Spacer(),
                    Text(
                      '크게',
                      style: TextStyle(color: AppColors.muted, fontSize: 11),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.greenPale,
                    borderRadius: BorderRadius.circular(17),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '미리보기',
                        style: TextStyle(fontWeight: FontWeight.w900),
                      ),
                      SizedBox(height: 4),
                      Text('오늘도 우리 아이의 작은 성장을 기록했어요.'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const _SettingsIcon(
                      icon: Icons.cloud_sync_rounded,
                      color: Color(0xFF65A341),
                      background: AppColors.greenPale,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '데이터 백업',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          Text(
                            '아이 ${viewModel.children.length}명 · 기록 ${viewModel.records.length}개',
                            style: const TextStyle(color: AppColors.muted),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 17),
                FilledButton.icon(
                  onPressed: () => _exportData(context),
                  icon: const Icon(Icons.file_download_outlined),
                  label: const Text('데이터 내보내기'),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(56, 54),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(17),
                    ),
                    side: const BorderSide(color: AppColors.sky),
                  ),
                  onPressed: () => _restoreData(context),
                  icon: const Icon(Icons.settings_backup_restore_rounded),
                  label: const Text(
                    '데이터 복구',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                ),
                const SizedBox(height: 13),
                const Text(
                  '내보낸 JSON 파일에는 모든 아이, 사용자 항목, 달력 기록과 글씨 크기 설정이 포함됩니다.',
                  style: TextStyle(
                    color: AppColors.muted,
                    fontSize: 12,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 30),
      ],
    );
  }

  Future<void> _exportData(BuildContext context) async {
    try {
      final now = DateTime.now();
      final date =
          '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}';
      final bytes = Uint8List.fromList(
        utf8.encode(viewModel.exportBackupJson()),
      );
      final result = await FilePicker.saveFile(
        dialogTitle: '은선우 데이터 내보내기',
        fileName: 'eunseonwoo-backup-$date.json',
        type: FileType.custom,
        allowedExtensions: const ['json'],
        bytes: bytes,
      );
      if (!context.mounted || (result == null && !kIsWeb)) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('데이터 내보내기가 완료됐어요.')));
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('파일을 내보내지 못했어요. 다시 시도해 주세요.')),
      );
    }
  }

  Future<void> _restoreData(BuildContext context) async {
    try {
      final result = await FilePicker.pickFiles(
        dialogTitle: '은선우 백업 파일 선택',
        type: FileType.custom,
        allowedExtensions: const ['json'],
        allowMultiple: false,
        withData: true,
      );
      if (!context.mounted || result == null) return;
      final file = result.files.single;
      final bytes = file.bytes ?? await file.xFile.readAsBytes();
      final raw = utf8.decode(bytes);
      if (!context.mounted) return;
      final approved = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('데이터를 복구할까요?'),
          content: Text(
            '${file.name}의 데이터로 현재 기록을 교체합니다. 복구 전 현재 데이터를 먼저 내보내 두는 것을 권장해요.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('취소'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('복구'),
            ),
          ],
        ),
      );
      if (approved != true) return;
      await viewModel.restoreFromBackupJson(raw);
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('데이터 복구가 완료됐어요.')));
    } on FormatException {
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('올바른 은선우 백업 파일이 아닙니다.')));
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('데이터를 복구하지 못했어요. 파일을 확인해 주세요.')),
      );
    }
  }
}

class _SettingsIcon extends StatelessWidget {
  const _SettingsIcon({
    required this.icon,
    required this.color,
    required this.background,
  });

  final IconData icon;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 46,
      height: 46,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Icon(icon, color: color),
    );
  }
}
