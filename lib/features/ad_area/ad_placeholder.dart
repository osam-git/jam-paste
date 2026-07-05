import 'package:flutter/material.dart';

import '../../core/constants/app_spacing.dart';

/// 画面右側に表示する広告エリアのプレースホルダー。
///
/// 現時点では中央にラベルを表示するだけの簡易実装。将来的にはこの内容を
/// Google AdSense（もしくは他の広告SDK）の埋め込みに差し替える想定。
///
/// 使用例:
/// ```dart
/// const AdPlaceholder()
/// ```
class AdPlaceholder extends StatelessWidget {
  const AdPlaceholder({super.key});

  /// 広告エリアの固定幅。
  static const double width = 240;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: width,
      alignment: Alignment.center,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(
          left: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
      ),
      child: Text(
        '広告エリア（準備中）',
        textAlign: TextAlign.center,
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.6),
        ),
      ),
    );
  }
}
