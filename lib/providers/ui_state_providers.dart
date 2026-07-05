// StateProvider は Riverpod 3系で legacy.dart に移動している。
import 'package:flutter_riverpod/legacy.dart';

/// ログイン中ユーザーのID。
///
/// Auth機能が未実装のため、暫定的に固定のMockユーザーIDを返す。
/// Auth機能実装後は、認証状態に応じてこの値を更新する形に差し替える。
final currentUserIdProvider = StateProvider<String>((ref) => 'mock-user-1');

/// 現在選択中のPage（ページ）のID。
///
/// Sidebarでページをクリックすると更新され、Header・ClipCard一覧など
/// 複数のfeatureから参照される、アプリ全体で共有されるUI状態。
final selectedPageIdProvider = StateProvider<String?>((ref) => null);

/// フォルダ（Workspace）ごとの開閉状態を保持するMap。
///
/// key: Workspace.id, value: true=展開中 / false=折りたたみ中。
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
/// ワークスペース名が省略されて読めない場合に、ユーザーがSidebar右端の
/// ハンドルをドラッグして広げられるようにするためのUI状態。
final sidebarWidthProvider = StateProvider<double>((ref) => 260);
