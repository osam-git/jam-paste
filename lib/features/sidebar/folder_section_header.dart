import 'package:flutter/material.dart';

import '../../core/constants/app_spacing.dart';
import '../../shared_widgets/app_button.dart';
import '../../shared_widgets/app_dialog.dart';
import '../../shared_widgets/app_icon_button.dart';

/// 「フォルダ」見出し＋新規フォルダ作成ボタン。
///
/// ＋ボタンを押すとフォルダ作成ダイアログが開く。実際の作成処理（永続化）は
/// 次フェーズで実装するため、現時点ではダイアログを開閉できるところまで。
///
/// 使用例:
/// ```dart
/// const FolderSectionHeader()
/// ```
class FolderSectionHeader extends StatelessWidget {
  const FolderSectionHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'フォルダ',
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          AppIconButton(
            icon: Icons.add,
            size: 16,
            tooltip: '新規フォルダ',
            onPressed: () => _showCreateFolderDialog(context),
          ),
        ],
      ),
    );
  }

  void _showCreateFolderDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => AppDialog(
        title: 'フォルダ作成',
        content: const TextField(
          autofocus: true,
          decoration: InputDecoration(hintText: 'フォルダ名を入力'),
        ),
        actions: [
          AppTextButton(
            label: 'キャンセル',
            onPressed: () => Navigator.of(context).pop(),
          ),
          AppPrimaryButton(
            label: '作成する',
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}
