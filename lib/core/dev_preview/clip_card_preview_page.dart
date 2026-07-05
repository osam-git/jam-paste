import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/clip_card/clip_card_list.dart';
import '../../providers/ui_state_providers.dart';
import '../constants/app_spacing.dart';

// 開発用の確認ページ。ClipCard・ClipCardListの見た目と、検索クエリによる
// 絞り込みを確認するためのものであり、本番リリース前にこのファイルと
// "/dev/clip-cards" ルートは削除すること。
//
// Sidebarはまだ統合していないため、対象PageはMockデータの "page-1"
// （実験ページ）に固定している。ネストしたProviderScopeで
// selectedPageIdProviderを上書きしているため、他の開発用プレビューの
// 選択状態には影響しない。
class ClipCardPreviewPage extends StatelessWidget {
  const ClipCardPreviewPage({super.key});

  static const _fixedPageId = 'page-1';

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      overrides: [
        selectedPageIdProvider.overrideWith((ref) => _fixedPageId),
      ],
      child: Scaffold(
        appBar: AppBar(title: const Text('ClipCardプレビュー（開発用）')),
        body: Column(
          children: [
            const Padding(
              padding: EdgeInsets.all(AppSpacing.md),
              child: _DevSearchQuerySwitcher(),
            ),
            const Divider(height: 1),
            const Expanded(child: ClipCardList()),
          ],
        ),
      ),
    );
  }
}

/// 開発用の仮UI: searchQueryProviderを手動で切り替えるボタン群。
/// 絞り込みが正しく機能するかを確認するためだけの、動作確認専用コンポーネント。
class _DevSearchQuerySwitcher extends ConsumerWidget {
  const _DevSearchQuerySwitcher();

  static const _options = <String, String>{
    '（すべて）': '',
    'クリップ1': 'クリップ1',
    '長文': '長文',
    'ヒットしない検索': 'zzz_no_match',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final currentQuery = ref.watch(searchQueryProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '（開発用）searchQueryProvider 切り替え',
          style: theme.textTheme.labelLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final entry in _options.entries)
              ChoiceChip(
                label: Text(entry.key),
                selected: currentQuery == entry.value,
                onSelected: (_) =>
                    ref.read(searchQueryProvider.notifier).state =
                        entry.value,
              ),
          ],
        ),
      ],
    );
  }
}
