import 'package:flutter_riverpod/flutter_riverpod.dart';
// StateProvider は Riverpod 3系で legacy.dart に移動している。
import 'package:flutter_riverpod/legacy.dart';

import '../features/auth/auth_state_provider.dart';

/// ログイン中ユーザーのuid。
///
/// FirebaseAuthの認証状態（匿名 or Google連携済み）から導出する。
/// 認証がまだ完了していない一瞬の間はnullを返す。
///
/// 注意: 現時点ではまだFirestore接続をしていないため、Mock Repository上の
/// ダミーデータのownerId（'mock-user-1'固定）とは一致しない。そのため
/// Folder一覧が空になるのはこのフェーズでは想定内の挙動（Firestore接続時
/// に解消する）。
final currentUserIdProvider = Provider<String?>((ref) {
  return ref.watch(authStateChangesProvider).value?.uid;
});

/// 現在選択中のPage（ページ）のID。
///
/// Sidebarでページをクリックすると更新され、Header・ClipCard一覧など
/// 複数のfeatureから参照される、アプリ全体で共有されるUI状態。
final selectedPageIdProvider = StateProvider<String?>((ref) => null);

/// フォルダごとの開閉状態を保持するMap。
///
/// key: Folder.id, value: true=展開中 / false=折りたたみ中。
/// マップに存在しないフォルダは、参照側で「展開中」として扱う想定。
final folderExpansionProvider = StateProvider<Map<String, bool>>((ref) => {});

/// 検索バーの入力値。
///
/// 検索対象は常に「現在開いているページのみ」のため、selectedPageIdProvider
/// が変わったタイミングで空文字にクリアする（SearchBar側でref.listenして実施）。
/// 絞り込みロジック自体は次フェーズでClipCard一覧側に実装する。
final searchQueryProvider = StateProvider<String>((ref) => '');

/// Sidebarの幅（px）。
///
/// フォルダ名が省略されて読めない場合に、ユーザーがSidebar右端の
/// ハンドルをドラッグして広げられるようにするためのUI状態。
final sidebarWidthProvider = StateProvider<double>((ref) => 260);
