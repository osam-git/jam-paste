import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_spacing.dart';
import '../../models/folder.dart';
import '../../models/page_model.dart';
import '../../providers/repository_providers.dart';
import '../../providers/ui_state_providers.dart';
import '../../shared_widgets/app_button.dart';
import '../ad_area/ad_placeholder.dart';
import '../auth/auth_state_provider.dart';
import '../clip_card/clip_card_list.dart';
import '../header/header.dart' show Header;
import '../paste_area/clipboard_paste_listener.dart';
import '../paste_area/paste_area.dart';
import '../search/search_bar.dart';
import '../sidebar/page_actions.dart';
import '../sidebar/page_tile.dart';
import '../sidebar/sidebar_header.dart';
import '../sidebar/sidebar_providers.dart';

/// 画面右側に広告エリアを表示するかどうかの幅の閾値（HomePageと同じ値）。
const double _adAreaBreakpoint = 1024;

/// shareIdに紐づくFolderを取得する。
///
/// ownerIdによる絞り込みは行わない（＝誰の共有フォルダかは問わない）。
/// 該当するFolderが存在しない場合はnullを返す。
final folderByShareIdProvider = FutureProvider.family<Folder?, String>((
  ref,
  shareId,
) {
  return ref.watch(folderRepositoryProvider).fetchByShareId(shareId);
});

/// 共有リンク（"/share/:shareId"）でアクセスした際に表示する画面。
///
/// ホーム画面とは異なり、認証状態（誰であるか）は一切問わない。ただし
/// Firestoreのセキュリティルールが`request.auth != null`を要求するため、
/// 裏側で自動匿名ログインだけは済ませておく必要がある
/// （[autoAnonymousSignInProvider]、ホーム画面の[AuthGate]と同じ仕組み）。
///
/// 使用例:
/// ```dart
/// SharedFolderPage(shareId: shareId)
/// ```
class SharedFolderPage extends ConsumerWidget {
  const SharedFolderPage({super.key, required this.shareId});

  final String shareId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(autoAnonymousSignInProvider);
    final authState = ref.watch(authStateChangesProvider);

    if (authState.isLoading || authState.value == null) {
      return const _SharedFolderLoadingScreen();
    }

    final folderAsync = ref.watch(folderByShareIdProvider(shareId));

    return folderAsync.when(
      data: (folder) {
        if (folder == null) return const _InvalidShareLinkView();

        // selectedPageId・searchQueryはホーム画面と共有するとお互いの状態が
        // 混ざってしまうため、この画面専用のスコープに閉じ込める
        // （dev_preview/clip_card_preview_page.dartと同じ手法）。
        return ProviderScope(
          overrides: [
            selectedPageIdProvider.overrideWith((ref) => null),
            searchQueryProvider.overrideWith((ref) => ''),
          ],
          child: _SharedFolderScaffold(folder: folder),
        );
      },
      loading: () => const _SharedFolderLoadingScreen(),
      error: (error, stackTrace) => const _InvalidShareLinkView(),
    );
  }
}

class _SharedFolderLoadingScreen extends StatelessWidget {
  const _SharedFolderLoadingScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}

class _InvalidShareLinkView extends StatelessWidget {
  const _InvalidShareLinkView();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.link_off,
              size: 40,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text('このリンクは無効です', style: theme.textTheme.titleMedium),
            const SizedBox(height: AppSpacing.xs),
            Text(
              '共有フォルダが見つかりませんでした。URLをご確認ください。',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// HomePageの3カラム構成を踏襲した、共有フォルダ専用のレイアウト。
class _SharedFolderScaffold extends StatelessWidget {
  const _SharedFolderScaffold({required this.folder});

  final Folder folder;

  @override
  Widget build(BuildContext context) {
    final showAdArea = MediaQuery.sizeOf(context).width >= _adAreaBreakpoint;

    return Scaffold(
      body: ClipboardPasteListener(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _SharedSidebar(folder: folder),
            Expanded(child: _SharedMainContent(folder: folder)),
            if (showAdArea) const AdPlaceholder(),
          ],
        ),
      ),
    );
  }
}

/// 共有されたFolder配下のPage一覧のみを表示するSidebar。
///
/// 通常のSidebar（[Sidebar]）と異なり、他のFolderの一覧や「＋新規フォルダ」
/// ボタンは表示しない。「共有された1つのFolderの中身だけ」にアクセスできる
/// 画面のため。
class _SharedSidebar extends ConsumerWidget {
  const _SharedSidebar({required this.folder});

  final Folder folder;

  static const double _width = 260;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final pagesAsync = ref.watch(pagesByFolderProvider(folder.id));

    return SizedBox(
      width: _width,
      child: Container(
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          border: Border(
            right: BorderSide(color: theme.colorScheme.outlineVariant),
          ),
        ),
        child: Column(
          children: [
            const SidebarHeader(),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.xs,
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.folder_shared_outlined,
                    size: 16,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      folder.name,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Expanded(
              child: pagesAsync.when(
                data: (pages) {
                  final sorted = [...pages]
                    ..sort((a, b) => a.order.compareTo(b.order));
                  return ListView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xs,
                    ),
                    children: [
                      for (final page in sorted) PageTile(page: page),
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
                    'ページの読み込みに失敗しました',
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.xs,
                AppSpacing.md,
                AppSpacing.sm,
              ),
              child: Align(
                alignment: Alignment.centerLeft,
                child: AppTextButton(
                  label: '新規ページ',
                  icon: Icons.add,
                  onPressed: () =>
                      showCreatePageDialog(context, ref, folder.id),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 「共有フォルダ：（フォルダ名） › （ページ名）」を表示するHeader。
///
/// 通常のHeader（[Header]）はownerIdで絞り込まれたFolder一覧を前提とする
/// [selectedFolderPageProvider] に依存しており、共有画面の閲覧者（＝Folder
/// の所有者ではない）には使えないため、folderId基準で組み立てた専用実装。
class _SharedFolderHeader extends ConsumerWidget {
  const _SharedFolderHeader({required this.folder});

  final Folder folder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final selectedPageId = ref.watch(selectedPageIdProvider);
    final pages = ref.watch(pagesByFolderProvider(folder.id)).value;

    PageModel? currentPage;
    if (selectedPageId != null && pages != null) {
      for (final page in pages) {
        if (page.id == selectedPageId) {
          currentPage = page;
          break;
        }
      }
    }

    return Container(
      height: Header.height,
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(
          bottom: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.ios_share,
            size: 16,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: AppSpacing.xs),
          Text(
            '共有フォルダ：${folder.name}',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          if (currentPage != null) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
              child: Icon(
                Icons.chevron_right,
                size: 16,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            Text(
              currentPage.title,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SharedMainContent extends StatelessWidget {
  const _SharedMainContent({required this.folder});

  final Folder folder;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _SharedFolderHeader(folder: folder),
        Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: const [
              AppSearchBar(),
              SizedBox(height: AppSpacing.md),
              PasteArea(),
            ],
          ),
        ),
        const Expanded(child: ClipCardList()),
      ],
    );
  }
}
