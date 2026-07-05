import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/folder.dart';
import '../../models/page_model.dart';
import '../../providers/repository_providers.dart';
import '../../providers/ui_state_providers.dart';

/// FolderとそれにぶらさがるPageの組。
class FolderPage {
  const FolderPage({required this.folder, required this.page});

  final Folder folder;
  final PageModel page;
}

/// 現在のユーザーが所有する全Folderについて、配下の全Pageを取得する。
///
/// PageRepositoryにはID直接指定での取得手段（fetchById）がないため、
/// Folder一覧を取得したうえで各FolderのPage一覧を取得し、まとめて返す。
final allFolderPagesProvider = FutureProvider<List<FolderPage>>((ref) async {
  final ownerId = ref.watch(currentUserIdProvider);
  if (ownerId == null) return const <FolderPage>[];

  final folders = await ref.watch(folderRepositoryProvider).fetchAll(ownerId);
  final pageRepository = ref.watch(pageRepositoryProvider);

  final result = <FolderPage>[];
  for (final folder in folders) {
    final pages = await pageRepository.fetchAllByFolder(folder.id);
    for (final page in pages) {
      result.add(FolderPage(folder: folder, page: page));
    }
  }
  return result;
});

/// 現在選択中のPageと、その親Folderの組。
///
/// 未選択（selectedPageIdがnull）、または該当するPageが見つからない場合は
/// `AsyncData(null)`。
///
/// FutureProvider + `ref.watch(allFolderPagesProvider.future)`
/// （`.future`コンビネータ）ではなく、[allFolderPagesProvider] の
/// AsyncValueを[AsyncValue.whenData]で変換する形にしている。`.future`
/// コンビネータはRiverpod内部でproxy_provider_listenableという仕組みを
/// 使うが、依存先のFutureがウィジェットの初回build中にほぼ同期的に解決
/// すると、「setState() or markNeedsBuild() called during build」が
/// 発生することがあるため、それを避けるための実装。
final selectedFolderPageProvider = Provider<AsyncValue<FolderPage?>>((ref) {
  final pageId = ref.watch(selectedPageIdProvider);
  if (pageId == null) return const AsyncData(null);

  final pairsAsync = ref.watch(allFolderPagesProvider);
  return pairsAsync.whenData((pairs) {
    for (final pair in pairs) {
      if (pair.page.id == pageId) return pair;
    }
    return null;
  });
});
