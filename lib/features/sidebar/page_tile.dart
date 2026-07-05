import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_spacing.dart';
import '../../models/page_model.dart';
import '../../providers/ui_state_providers.dart';

/// フォルダ配下に表示する1ページ分のタイル。
///
/// クリックすると [selectedPageIdProvider] が更新され、選択中のページは
/// 背景色を変えて強調表示される。選択状態はHeaderやClipCard一覧など、
/// 他のfeatureからも同じProviderを参照することで共有される。
///
/// 使用例:
/// ```dart
/// PageTile(page: page)
/// ```
class PageTile extends ConsumerWidget {
  const PageTile({super.key, required this.page});

  final PageModel page;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedPageId = ref.watch(selectedPageIdProvider);
    final isSelected = selectedPageId == page.id;
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () =>
              ref.read(selectedPageIdProvider.notifier).state = page.id,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.xs,
            ),
            decoration: BoxDecoration(
              // 選択中でも薄い色の塗りつぶしにはせず純白のままにし、
              // 左側の黒い細線のみで選択状態を示す。
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppRadius.sm),
              border: isSelected
                  ? const Border(
                      left: BorderSide(color: Colors.black, width: 2),
                    )
                  : null,
            ),
            child: Row(
              children: [
                Icon(
                  Icons.description_outlined,
                  size: 16,
                  color: isSelected
                      ? colorScheme.primary
                      : colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    page.title,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: isSelected ? colorScheme.primary : null,
                      fontWeight: isSelected
                          ? FontWeight.w600
                          : FontWeight.normal,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
