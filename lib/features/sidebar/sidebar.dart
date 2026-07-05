import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_spacing.dart';
import 'folder_section_header.dart';
import 'folder_tile.dart';
import 'sidebar_header.dart';
import 'sidebar_providers.dart';

/// アプリ左側に固定表示するSidebar全体のエントリーポイント。
///
/// 上からロゴ＋アプリ名（[SidebarHeader]）、「フォルダ」見出し
/// （[FolderSectionHeader]）、Workspace（フォルダ）の縦スクロール可能な
/// 一覧（[FolderTile]）で構成される。
///
/// 使用例:
/// ```dart
/// const Sidebar()
/// ```
class Sidebar extends ConsumerWidget {
  const Sidebar({super.key});

  /// Sidebarの固定幅。
  static const double width = 260;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final workspacesAsync = ref.watch(workspacesProvider);
    final theme = Theme.of(context);

    return Container(
      width: width,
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
            child: workspacesAsync.when(
              data: (workspaces) {
                final sorted = [...workspaces]
                  ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
                return ListView(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  children: [
                    for (final workspace in sorted)
                      FolderTile(workspace: workspace),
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
        ],
      ),
    );
  }
}
