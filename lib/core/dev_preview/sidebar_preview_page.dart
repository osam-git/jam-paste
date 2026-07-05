import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/sidebar/sidebar.dart';
import '../../providers/ui_state_providers.dart';
import '../constants/app_spacing.dart';

// 開発用の確認ページ。Sidebarの見た目・開閉・選択状態の動作を確認するため
// のものであり、本番リリース前にこのファイルと "/dev/sidebar" ルートは
// 削除すること（Sidebarのホーム画面への組み込みは次フェーズで行う）。
class SidebarPreviewPage extends ConsumerWidget {
  const SidebarPreviewPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedPageId = ref.watch(selectedPageIdProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Sidebarプレビュー（開発用）')),
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Sidebar(),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Text(
                '選択中のPage ID: ${selectedPageId ?? "(未選択)"}',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
