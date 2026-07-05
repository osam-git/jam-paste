import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_spacing.dart';
import '../../models/page_model.dart';
import '../../providers/ui_state_providers.dart';
import '../../shared_widgets/app_icon_button.dart';
import 'page_actions.dart';

/// フォルダ配下に表示する1ページ分のタイル。
///
/// クリックすると [selectedPageIdProvider] が更新され、選択中のページは
/// 背景色を変えて強調表示される。選択状態はHeaderやClipCard一覧など、
/// 他のfeatureからも同じProviderを参照することで共有される。
///
/// 右端の「・・・」メニューから、ページ名の編集・削除（配下Clipのカスケード
/// 削除を含む）ができる。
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
              // 枠線ではなく、背景をわずかに濃いグレーにするだけの
              // 自然な表現で選択状態を示す。
              color: isSelected ? const Color(0xFFF0F0F0) : Colors.white,
              borderRadius: BorderRadius.circular(AppRadius.sm),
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
                Builder(
                  builder: (menuContext) => AppIconButton(
                    icon: Icons.more_horiz,
                    size: 14,
                    tooltip: 'メニュー',
                    onPressed: () => _showPageMenu(menuContext, ref),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showPageMenu(BuildContext context, WidgetRef ref) async {
    final renderBox = context.findRenderObject() as RenderBox;
    final overlay =
        Overlay.of(context).context.findRenderObject() as RenderBox;
    final position = RelativeRect.fromRect(
      Rect.fromPoints(
        renderBox.localToGlobal(Offset.zero, ancestor: overlay),
        renderBox.localToGlobal(
          renderBox.size.bottomRight(Offset.zero),
          ancestor: overlay,
        ),
      ),
      Offset.zero & overlay.size,
    );

    final selected = await showMenu<String>(
      context: context,
      position: position,
      items: const [
        PopupMenuItem(value: 'edit', child: Text('編集')),
        PopupMenuItem(value: 'delete', child: Text('削除')),
      ],
    );

    if (selected == null || !context.mounted) return;
    if (selected == 'edit') {
      await showEditPageDialog(context, ref, page);
    } else {
      await showDeletePageDialog(context, ref, page);
    }
  }
}
