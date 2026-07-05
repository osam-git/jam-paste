import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/folder.dart';
import '../../models/page_model.dart';
import '../../providers/repository_providers.dart';
import '../../providers/ui_state_providers.dart';

/// 現在のユーザーが所有するFolder（Sidebar上の「フォルダ」）一覧を取得する。
///
/// 認証がまだ完了していない（ownerIdがnull）間は空リストを返す。
final foldersProvider = FutureProvider<List<Folder>>((ref) {
  final ownerId = ref.watch(currentUserIdProvider);
  if (ownerId == null) return Future.value(const <Folder>[]);

  final repository = ref.watch(folderRepositoryProvider);
  return repository.fetchAll(ownerId);
});

/// 指定したFolder配下のPage（Sidebar上の「ページ」）一覧を取得する。
final pagesByFolderProvider = FutureProvider.family<List<PageModel>, String>((
  ref,
  folderId,
) {
  final repository = ref.watch(pageRepositoryProvider);
  return repository.fetchAllByFolder(folderId);
});
