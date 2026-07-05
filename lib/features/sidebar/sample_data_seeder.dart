import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/id_generator.dart';
import '../../models/folder.dart';
import '../../providers/repository_providers.dart';
import '../../providers/ui_state_providers.dart';
import 'sidebar_providers.dart';

// ============================================================================
// ⚠️ 動作確認用の一時的な仕組み（本実装ではない）
// ============================================================================
//
// 本来の仕様は「新規ユーザーは空のFolder一覧から始まる」であり、これは
// 変更しない。以下の自動生成ロジックは、Firestore接続後の動作確認を
// しやすくするためだけの一時的なデモ用コードであり、確認が終わったら
// [sampleFolderAutoSeedProvider] の呼び出し元（auth_gate.dart）ごと
// 削除してよい。
//
// --- 動作確認のためのデータ投入方法（2通り） -------------------------------
//
// 方法1（このファイルが実装している方法）:
//   初回ログイン時、自分のownerIdのFolderが0件であれば、サンプルFolder
//   （実験・研究・開発）を自動生成する。[sampleFolderAutoSeedProvider] が
//   authが確定した最初のタイミングで一度だけ実行する。
//
// 方法2（手動でFirestoreコンソールから作成する場合の手順）:
//   1. Firebase ConsoleでFirestore Databaseを開く
//   2. `folders` コレクションを作成し、ドキュメントを1件追加する
//      フィールド例:
//        id        : (ドキュメントIDと同じ文字列。例 "sample-folder-1")
//        ownerId   : ブラウザのDevTools等で確認した自分のuid
//                    （匿名ログインの場合、FirebaseAuthのUser.uidを
//                    console.log 等で確認する）
//        name      : "実験"
//        shareId   : (null のままでよい)
//        createdAt : Timestamp型で現在時刻
//   3. アプリをリロードすると、そのFolderがSidebarに表示される
// ----------------------------------------------------------------------------

/// currentUserIdProviderが確定した最初のタイミングで、
/// [seedSampleFoldersIfEmpty] を1回だけ呼び出す副作用専用のProvider。
final sampleFolderAutoSeedProvider = Provider<void>((ref) {
  var hasTriggered = false;

  ref.listen<String?>(
    currentUserIdProvider,
    (previous, next) {
      if (next == null || hasTriggered) return;
      hasTriggered = true;
      seedSampleFoldersIfEmpty(ref, next).then((_) {
        ref.invalidate(foldersProvider);
      });
    },
    fireImmediately: true,
  );
});

/// 初回ログイン時、Folderが0件ならサンプルFolder（実験・研究・開発）を
/// 自動生成する。
Future<void> seedSampleFoldersIfEmpty(Ref ref, String ownerId) async {
  final repository = ref.read(folderRepositoryProvider);
  final existing = await repository.fetchAll(ownerId);
  if (existing.isNotEmpty) return;

  final now = DateTime.now();
  for (final name in ['実験', '研究', '開発']) {
    await repository.create(
      Folder(
        id: generateId('folder'),
        ownerId: ownerId,
        name: name,
        createdAt: now,
      ),
    );
  }
}
