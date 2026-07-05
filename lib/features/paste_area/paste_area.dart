import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_spacing.dart';
import '../../providers/ui_state_providers.dart';

/// 検索バー直下に固定表示する、クリップ新規作成の案内エリア。
///
/// 破線ボーダーの角丸ボックスで、通常のカード（AppCardなど）とは
/// 視覚的に区別される。Cmd+V / Ctrl+V のキーボードショートカットのみで
/// 反応する想定のため、クリックしても何も起きないようonTapは設定しない。
/// ホバーエフェクト等クリック可能に見えるスタイルも付けない。
///
/// 実際のペースト検知・保存処理は次フェーズ（クリップ機能実装時）に行う。
///
/// 使用例:
/// ```dart
/// const PasteArea()
/// ```
class PasteArea extends ConsumerWidget {
  const PasteArea({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final selectedPageId = ref.watch(selectedPageIdProvider);

    if (selectedPageId == null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
        alignment: Alignment.center,
        child: Text(
          'ページを選択してください',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      );
    }

    return CustomPaint(
      painter: _DashedRoundedBorderPainter(
        color: theme.colorScheme.outlineVariant,
        radius: AppRadius.md,
      ),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          vertical: AppSpacing.xl,
          horizontal: AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.content_paste_go_outlined,
              size: 28,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              '⌘ + V または Ctrl + V で新しいクリップを作成',
              style: theme.textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              '貼り付けた内容は自動保存されます',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

/// 角丸の破線ボーダーを描画するPainter。
///
/// Flutterの[BoxDecoration]は破線ボーダーを標準サポートしないため、
/// 角丸矩形のPathを一定間隔で区切って描画することで実現している。
class _DashedRoundedBorderPainter extends CustomPainter {
  const _DashedRoundedBorderPainter({required this.color, required this.radius});

  static const double _strokeWidth = 1.5;
  static const double _dashWidth = 6;
  static const double _gapWidth = 4;

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final rRect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    final path = Path()..addRRect(rRect);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = _strokeWidth;

    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final next = distance + _dashWidth;
        canvas.drawPath(
          metric.extractPath(distance, next.clamp(0, metric.length)),
          paint,
        );
        distance = next + _gapWidth;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedRoundedBorderPainter oldDelegate) {
    return color != oldDelegate.color || radius != oldDelegate.radius;
  }
}
