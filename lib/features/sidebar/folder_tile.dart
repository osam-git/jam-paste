import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_spacing.dart';
import '../../models/folder.dart';
import '../../providers/ui_state_providers.dart';
import '../../shared_widgets/app_button.dart';
import '../../shared_widgets/app_card.dart';
import '../../shared_widgets/app_icon_button.dart';
import '../../shared_widgets/app_toast.dart';
import '../auth/auth_actions.dart';
import '../auth/auth_repository.dart';
import '../auth/auth_state_provider.dart';
import 'folder_actions.dart';
import 'page_actions.dart';
import 'page_tile.dart';
import 'sidebar_providers.dart';

/// 1フォルダ分のタイル。
///
/// ▼/▶の矢印で開閉でき、開閉状態は [folderExpansionProvider] に
/// グローバルに保持されるため、画面遷移しても保持される。展開時は配下の
/// Page一覧（[PageTile]）と「＋新規ページ」ボタンを表示する。
///
/// 使用例:
/// ```dart
/// FolderTile(folder: folder)
/// ```
class FolderTile extends ConsumerWidget {
  const FolderTile({super.key, required this.folder});

  final Folder folder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isExpanded = ref.watch(
      folderExpansionProvider.select((m) => m[folder.id] ?? true),
    );
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs / 2,
      ),
      child: AppCard(
        padding: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.xs,
              ),
              child: Row(
                children: [
                  AppIconButton(
                    icon: isExpanded
                        ? Icons.keyboard_arrow_down
                        : Icons.keyboard_arrow_right,
                    size: 16,
                    tooltip: isExpanded ? '折りたたむ' : '展開する',
                    onPressed: () => _toggleExpanded(ref),
                  ),
                  Expanded(
                    child: Text(
                      folder.name,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  AppTextButton(
                    label: '共有',
                    icon: Icons.ios_share,
                    onPressed: () => _handleShare(context, ref),
                  ),
                  Builder(
                    builder: (menuContext) => AppIconButton(
                      icon: Icons.more_horiz,
                      size: 16,
                      tooltip: 'メニュー',
                      onPressed: () => _showFolderMenu(menuContext, ref),
                    ),
                  ),
                ],
              ),
            ),
            if (isExpanded) ...[
              _FolderPageList(folderId: folder.id),
              Padding(
                padding: const EdgeInsets.only(
                  left: AppSpacing.lg,
                  bottom: AppSpacing.xs,
                ),
                child: AppTextButton(
                  label: '新規ページ',
                  icon: Icons.add,
                  onPressed: () => showCreatePageDialog(context, ref, folder.id),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// 「共有」ボタン押下時の認証チェックフック。
  ///
  /// 匿名ユーザーの場合はGoogleアカウント連携の確認ダイアログを挟む
  /// （連携完了後の共有リンク発行自体はフェーズ9で実装）。連携済みの場合は
  /// 「近日実装予定」のToastを表示するだけのプレースホルダーとする。
  Future<void> _handleShare(BuildContext context, WidgetRef ref) async {
    final user = ref.read(authStateChangesProvider).value;

    if (AuthRepository.isAnonymous(user)) {
      await showLinkGoogleAccountConfirmDialog(context, ref);
      return;
    }

    showAppToast(context, '共有リンク発行機能は近日実装予定です');
  }

  void _toggleExpanded(WidgetRef ref) {
    final current = ref.read(folderExpansionProvider);
    final isExpanded = current[folder.id] ?? true;
    ref.read(folderExpansionProvider.notifier).state = {
      ...current,
      folder.id: !isExpanded,
    };
  }

  Future<void> _showFolderMenu(BuildContext context, WidgetRef ref) async {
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
      await showEditFolderDialog(context, ref, folder);
    } else {
      await showDeleteFolderDialog(context, ref, folder);
    }
  }
}

class _FolderPageList extends ConsumerWidget {
  const _FolderPageList({required this.folderId});

  final String folderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pagesAsync = ref.watch(pagesByFolderProvider(folderId));

    return pagesAsync.when(
      data: (pages) {
        final sorted = [...pages]..sort((a, b) => a.order.compareTo(b.order));
        return Column(
          children: [
            for (final page in sorted)
              Padding(
                padding: const EdgeInsets.only(left: AppSpacing.md),
                child: PageTile(page: page),
              ),
          ],
        );
      },
      loading: () => const Padding(
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.xs,
        ),
        child: LinearProgressIndicator(),
      ),
      error: (error, stackTrace) => Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.xs,
        ),
        child: Text(
          'ページの読み込みに失敗しました',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ),
    );
  }
}
