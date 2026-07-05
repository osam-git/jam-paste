import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_spacing.dart';
import '../../providers/ui_state_providers.dart';
import 'folder_section_header.dart';
import 'folder_tile.dart';
import 'sidebar_header.dart';
import 'sidebar_providers.dart';
import 'sidebar_user_footer.dart';

/// アプリ左側に固定表示するSidebar全体のエントリーポイント。
///
/// 上からロゴ＋アプリ名（[SidebarHeader]）、「フォルダ」見出し
/// （[FolderSectionHeader]）、Folderの縦スクロール可能な
/// 一覧（[FolderTile]）で構成される。
///
/// 幅は[sidebarWidthProvider]で管理し、右端のハンドルをドラッグすると
/// フォルダ名が省略されないよう横に広げられる。
///
/// 使用例:
/// ```dart
/// const Sidebar()
/// ```
class Sidebar extends ConsumerWidget {
  const Sidebar({super.key});

  /// ドラッグでリサイズできる幅の範囲。
  static const double minWidth = 220;
  static const double maxWidth = 480;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final width = ref.watch(sidebarWidthProvider);
    final foldersAsync = ref.watch(foldersProvider);
    final theme = Theme.of(context);

    return SizedBox(
      width: width,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              border: Border(
                right: BorderSide(color: theme.colorScheme.outlineVariant),
              ),
            ),
            child: Column(
              children: [
                const SidebarHeader(),
                const FolderSectionHeader(),
                const SizedBox(height: AppSpacing.xs),
                Expanded(
                  child: foldersAsync.when(
                    data: (folders) {
                      final sorted = [...folders]
                        ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
                      return ListView(
                        padding: const EdgeInsets.only(bottom: AppSpacing.md),
                        children: [
                          for (final folder in sorted)
                            FolderTile(folder: folder),
                        ],
                      );
                    },
                    loading: () => const Center(
                      child: Padding(
                        padding: EdgeInsets.all(AppSpacing.lg),
                        child: CircularProgressIndicator(),
                      ),
                    ),
                    error: (error, stackTrace) => Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Text(
                        'フォルダの読み込みに失敗しました',
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                  ),
                ),
                const SidebarUserFooter(),
              ],
            ),
          ),
          // Row内の隣接ウィジェットにヒットテストを奪われないよう、
          // ハンドルの当たり判定はSidebar自身の幅の内側に収める。
          const Positioned(
            right: 0,
            top: 0,
            bottom: 0,
            width: 6,
            child: _SidebarResizeHandle(),
          ),
        ],
      ),
    );
  }
}

/// Sidebar右端の、幅をドラッグで変更するためのハンドル。
class _SidebarResizeHandle extends ConsumerWidget {
  const _SidebarResizeHandle();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MouseRegion(
      cursor: SystemMouseCursors.resizeLeftRight,
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onHorizontalDragUpdate: (details) {
          final current = ref.read(sidebarWidthProvider);
          final next = (current + details.delta.dx).clamp(
            Sidebar.minWidth,
            Sidebar.maxWidth,
          );
          ref.read(sidebarWidthProvider.notifier).state = next;
        },
        child: const SizedBox.expand(),
      ),
    );
  }
}
