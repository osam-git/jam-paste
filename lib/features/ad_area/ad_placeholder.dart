/// 画面右側に表示する広告エリア（Google AdSense）。
///
/// 実体は`dart.library.html`（≒Web向けコンパイルかどうか）で切り替える：
/// - Web向けビルド: [ad_placeholder_web.dart]（HtmlElementViewでAdSenseの
///   insタグを直接埋め込み、実際に広告を表示する）
/// - それ以外（`flutter test`のVMターゲット等）: [ad_placeholder_stub.dart]
///   （`package:web`がdart:js_interopに依存しておりVM上ではコンパイル
///   できないため、簡易プレースホルダーにフォールバックする）
///
/// 使用例:
/// ```dart
/// const AdPlaceholder()
/// ```
library;

export 'ad_placeholder_stub.dart'
    if (dart.library.html) 'ad_placeholder_web.dart';
