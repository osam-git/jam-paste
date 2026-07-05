import 'package:flutter/material.dart';

import '../core/constants/app_spacing.dart';

/// タイトル・本文・フッターアクションを持つ汎用ダイアログの枠組み。
///
/// 「全文を見る」ダイアログや「フォルダ作成」ダイアログなど、内容の異なる
/// 複数の用途で使い回せるように、本文とアクションはどちらも [Widget] /
/// `List<Widget>` で自由に差し替えられるようにしている。
///
/// 使用例:
/// ```dart
/// showDialog(
///   context: context,
///   builder: (context) => AppDialog(
///     title: 'フォルダ作成',
///     content: const TextField(),
///     actions: [
///       AppTextButton(label: 'キャンセル', onPressed: () => Navigator.pop(context)),
///       AppPrimaryButton(label: '作成する', onPressed: () => Navigator.pop(context)),
///     ],
///   ),
/// );
/// ```
class AppDialog extends StatelessWidget {
  const AppDialog({
    super.key,
    required this.title,
    required this.content,
    this.actions = const [],
    this.width = 420,
  });

  final String title;

  /// ダイアログ本文。任意の Widget を差し込める。
  final Widget content;

  /// フッターに右揃えで並ぶアクションボタン群。
  final List<Widget> actions;

  final double width;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(AppSpacing.lg),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: width),
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.titleLarge),
                const SizedBox(height: AppSpacing.md),
                content,
                if (actions.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.lg),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      for (var i = 0; i < actions.length; i++) ...[
                        if (i > 0) const SizedBox(width: AppSpacing.sm),
                        actions[i],
                      ],
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
