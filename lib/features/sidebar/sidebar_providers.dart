import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/page_model.dart';
import '../../models/workspace.dart';
import '../../providers/repository_providers.dart';
import '../../providers/ui_state_providers.dart';

/// 現在のユーザーが所有するWorkspace（Sidebar上の「フォルダ」）一覧を取得する。
final workspacesProvider = FutureProvider<List<Workspace>>((ref) {
  final repository = ref.watch(workspaceRepositoryProvider);
  final ownerId = ref.watch(currentUserIdProvider);
  return repository.fetchAll(ownerId);
});

/// 指定したWorkspace配下のPage（Sidebar上の「ページ」）一覧を取得する。
final pagesByWorkspaceProvider =
    FutureProvider.family<List<PageModel>, String>((ref, workspaceId) {
  final repository = ref.watch(pageRepositoryProvider);
  return repository.fetchAllByWorkspace(workspaceId);
});
