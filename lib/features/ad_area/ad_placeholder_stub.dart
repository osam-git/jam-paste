import 'package:flutter/material.dart';

import '../../core/constants/app_spacing.dart';

/// [AdPlaceholder]のフォールバック実装。
///
/// `flutter test`のVMターゲットなど、`dart:html`（≒Web向けコンパイル）が
/// 使えない環境向け。実際のAdSense埋め込みは`ad_placeholder_web.dart`を
/// 参照。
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
        '広告エリア',
        textAlign: TextAlign.center,
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.6),
        ),
      ),
    );
  }
}
