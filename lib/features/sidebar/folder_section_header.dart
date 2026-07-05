import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_spacing.dart';
import '../../shared_widgets/app_icon_button.dart';
import 'folder_actions.dart';

/// 「フォルダ」見出し＋新規フォルダ作成ボタン。
///
/// ＋ボタンを押すとフォルダ作成ダイアログが開き、入力した名前で
/// [createFolder] を呼び出してMock Repositoryに反映する。
///
/// 使用例:
/// ```dart
/// const FolderSectionHeader()
/// ```
class FolderSectionHeader extends ConsumerWidget {
  const FolderSectionHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
            onPressed: () => showCreateFolderDialog(context, ref),
          ),
        ],
      ),
    );
  }
}
