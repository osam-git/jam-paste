import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_spacing.dart';
import '../../providers/ui_state_providers.dart';

/// 現在開いているページ内を検索するための検索バー。
///
/// 入力値は [searchQueryProvider] に反映され、他のfeature（次フェーズの
/// ClipCard一覧など）から参照できる。実際の絞り込みロジックはここでは行わない。
///
/// 検索対象は常に「現在開いているページのみ」のため、選択中のPageが変わると
/// 自動的に検索クエリをクリアする。
///
/// 使用例:
/// ```dart
/// const AppSearchBar()
/// ```
class AppSearchBar extends ConsumerStatefulWidget {
  const AppSearchBar({super.key});

  @override
  ConsumerState<AppSearchBar> createState() => _AppSearchBarState();
}

class _AppSearchBarState extends ConsumerState<AppSearchBar> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: ref.read(searchQueryProvider));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final selectedPageId = ref.watch(selectedPageIdProvider);

    // ページが切り替わったら検索クエリをクリアする。
    ref.listen<String?>(selectedPageIdProvider, (previous, next) {
      if (previous == next) return;
      ref.read(searchQueryProvider.notifier).state = '';
      _controller.clear();
    });

    // Providerの値が外部要因（上記クリア処理含む）で変わった場合、表示にも反映する。
    ref.listen<String>(searchQueryProvider, (previous, next) {
      if (_controller.text == next) return;
      _controller.value = _controller.value.copyWith(
        text: next,
        selection: TextSelection.collapsed(offset: next.length),
      );
    });

    final isEnabled = selectedPageId != null;

    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Row(
        children: [
          Icon(
            Icons.search,
            size: 18,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: isEnabled
                ? TextField(
                    controller: _controller,
                    onChanged: (value) =>
                        ref.read(searchQueryProvider.notifier).state = value,
                    style: theme.textTheme.bodyMedium,
                    decoration: const InputDecoration(
                      isDense: true,
                      border: InputBorder.none,
                      hintText: '検索（タイトル・コメント・本文）',
                    ),
                  )
                : Text(
                    'ページを選択してください',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
          ),
          if (isEnabled) ...[
            const SizedBox(width: AppSpacing.sm),
            Text(
              '⌘K',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant.withValues(
                  alpha: 0.6,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
