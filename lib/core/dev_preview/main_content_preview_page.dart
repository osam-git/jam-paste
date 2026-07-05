import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/header/header.dart';
import '../../features/header/header_providers.dart';
import '../../features/paste_area/paste_area.dart';
import '../../features/search/search_bar.dart';
import '../../providers/ui_state_providers.dart';
import '../constants/app_spacing.dart';

// 開発用の確認ページ。Header・検索バー・ペーストエリアの見た目と、
// selectedPageIdProviderに応じた表示切り替えを確認するためのものであり、
// 本番リリース前にこのファイルと "/dev/main-content" ルートは削除すること。
//
// Sidebarはまだ統合していないため、下部の切り替えボタンは動作確認のためだけの
// 仮UIであり、本番の導線ではない。
class MainContentPreviewPage extends ConsumerWidget {
  const MainContentPreviewPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Header/検索バー/ペーストエリア プレビュー（開発用）')),
      body: Column(
        children: [
          const Header(),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const AppSearchBar(),
                const SizedBox(height: AppSpacing.md),
                const PasteArea(),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: const _DevPageSwitcher(),
            ),
          ),
        ],
      ),
    );
  }
}

/// 開発用の仮UI: selectedPageIdProviderを手動で切り替えるボタン群。
/// Sidebar未統合の間だけ使用する、動作確認専用のコンポーネント。
class _DevPageSwitcher extends ConsumerWidget {
  const _DevPageSwitcher();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final pairsAsync = ref.watch(allWorkspacePagesProvider);
    final selectedPageId = ref.watch(selectedPageIdProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '（開発用）selectedPageIdProvider 切り替え',
          style: theme.textTheme.labelLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        pairsAsync.when(
          data: (pairs) {
            return Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                ChoiceChip(
                  label: const Text('未選択'),
                  selected: selectedPageId == null,
                  onSelected: (_) =>
                      ref.read(selectedPageIdProvider.notifier).state = null,
                ),
                for (final pair in pairs)
                  ChoiceChip(
                    label: Text('${pair.workspace.name} / ${pair.page.title}'),
                    selected: selectedPageId == pair.page.id,
                    onSelected: (_) =>
                        ref.read(selectedPageIdProvider.notifier).state =
                            pair.page.id,
                  ),
              ],
            );
          },
          loading: () => const CircularProgressIndicator(),
          error: (error, stackTrace) => Text('読み込みに失敗しました: $error'),
        ),
      ],
    );
  }
}
