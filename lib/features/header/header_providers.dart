import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/page_model.dart';
import '../../models/workspace.dart';
import '../../providers/repository_providers.dart';
import '../../providers/ui_state_providers.dart';

/// WorkspaceとそれにぶらさがるPageの組。
class WorkspacePage {
  const WorkspacePage({required this.workspace, required this.page});

  final Workspace workspace;
  final PageModel page;
}

/// 現在のユーザーが所有する全Workspaceについて、配下の全Pageを取得する。
///
/// PageRepositoryにはID直接指定での取得手段（fetchById）がないため、
/// Workspace一覧を取得したうえで各WorkspaceのPage一覧を取得し、まとめて返す。
final allWorkspacePagesProvider = FutureProvider<List<WorkspacePage>>((
  ref,
) async {
  final ownerId = ref.watch(currentUserIdProvider);
  final workspaces = await ref
      .watch(workspaceRepositoryProvider)
      .fetchAll(ownerId);
  final pageRepository = ref.watch(pageRepositoryProvider);

  final result = <WorkspacePage>[];
  for (final workspace in workspaces) {
    final pages = await pageRepository.fetchAllByWorkspace(workspace.id);
    for (final page in pages) {
      result.add(WorkspacePage(workspace: workspace, page: page));
    }
  }
  return result;
});

/// 現在選択中のPageと、その親Workspaceの組。
///
/// 未選択（selectedPageIdがnull）、または該当するPageが見つからない場合はnull。
final selectedWorkspacePageProvider = FutureProvider<WorkspacePage?>((
  ref,
) async {
  final pageId = ref.watch(selectedPageIdProvider);
  if (pageId == null) return null;

  final pairs = await ref.watch(allWorkspacePagesProvider.future);
  for (final pair in pairs) {
    if (pair.page.id == pageId) return pair;
  }
  return null;
});
