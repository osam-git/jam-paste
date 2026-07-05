import 'package:flutter/material.dart';

import '../core/constants/app_spacing.dart';
import 'app_button.dart';
import 'app_dialog.dart';

/// フォルダ・ページ・クリップの削除など、破壊的な操作の前に表示する
/// 共通の確認ダイアログ。「本当に削除しますか？」＋対象名＋
/// キャンセル/削除ボタンで構成される。
///
/// キャンセル、または削除確定のいずれかを返す（ダイアログ外タップ等で
/// 閉じられた場合はfalse扱い）。
///
/// 使用例:
/// ```dart
/// final confirmed = await showAppConfirmDialog(
///   context,
///   targetName: folder.name,
///   description: '配下のページとクリップもすべて削除されます。',
/// );
/// if (!confirmed) return;
/// ```
Future<bool> showAppConfirmDialog(
  BuildContext context, {
  required String targetName,
  String? description,
  String confirmLabel = '削除',
  String title = '本当に削除しますか？',
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      final theme = Theme.of(dialogContext);
      return AppDialog(
        title: title,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              targetName,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            if (description != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                description,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
        actions: [
          AppTextButton(
            label: 'キャンセル',
            onPressed: () => Navigator.of(dialogContext).pop(false),
          ),
          AppPrimaryButton(
            label: confirmLabel,
            onPressed: () => Navigator.of(dialogContext).pop(true),
          ),
        ],
      );
    },
  );
  return result ?? false;
}
