import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_spacing.dart';
import '../../providers/ui_state_providers.dart';
import 'clip_card.dart';
import 'clip_card_providers.dart';

/// 選択中Page配下のClip一覧を、検索クエリで絞り込んで縦一列に表示する。
///
/// [selectedPageIdProvider] が未選択の場合はプレースホルダーを表示し、
/// [searchQueryProvider] の値でタイトル・本文・コメントを対象に
/// 大文字小文字を無視した部分一致で絞り込みを行う。
///
/// 使用例:
/// ```dart
/// const ClipCardList()
/// ```
class ClipCardList extends ConsumerWidget {
  const ClipCardList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final selectedPageId = ref.watch(selectedPageIdProvider);

    if (selectedPageId == null) {
      return Center(
        child: Text(
          'ページを選択してください',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      );
    }

    final clipsAsync = ref.watch(clipsByPageProvider(selectedPageId));
    final query = ref.watch(searchQueryProvider).trim().toLowerCase();

    return clipsAsync.when(
      data: (clips) {
        final filtered = query.isEmpty
            ? clips
            : clips.where((clip) {
                return clip.title.toLowerCase().contains(query) ||
                    clip.content.toLowerCase().contains(query) ||
                    (clip.comment ?? '').toLowerCase().contains(query);
              }).toList();

        if (filtered.isEmpty) {
          return Center(
            child: Text(
              'クリップがありません',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.all(AppSpacing.md),
          itemCount: filtered.length,
          separatorBuilder: (context, index) =>
              const SizedBox(height: AppSpacing.sm),
          itemBuilder: (context, index) => ClipCard(clip: filtered[index]),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) => Center(
        child: Text(
          'クリップの読み込みに失敗しました',
          style: theme.textTheme.bodyMedium,
        ),
      ),
    );
  }
}
