import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_spacing.dart';
import '../../providers/ui_state_providers.dart';

/// 検索バー直下に固定表示する、クリップ新規作成の案内エリア。
///
/// 純黒背景・白文字の角丸ボックスで、通常のカード（白背景）とは
/// はっきり視覚的に区別される。Cmd+V / Ctrl+V のキーボードショートカット
/// のみで反応する想定のため、クリックしても何も起きないようonTapは
/// 設定しない。ホバーエフェクト等クリック可能に見えるスタイルも付けない。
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
    final isEnabled = selectedPageId != null;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        vertical: AppSpacing.xl,
        horizontal: AppSpacing.lg,
      ),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.content_paste_go_outlined,
            size: 28,
            color: isEnabled ? Colors.white : Colors.white38,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            isEnabled ? '⌘ + V または Ctrl + V で新しいクリップを作成' : 'ページを選択してください',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: isEnabled ? Colors.white : Colors.white38,
            ),
            textAlign: TextAlign.center,
          ),
          if (isEnabled) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              '貼り付けた内容は自動保存されます',
              style: theme.textTheme.bodySmall?.copyWith(
                color: Colors.white70,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}
