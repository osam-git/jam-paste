import 'dart:ui_web' as ui_web;

import 'package:flutter/material.dart';
import 'package:web/web.dart' as web;

import '../../core/constants/app_spacing.dart';

/// 画面右側に表示する広告エリア（Google AdSense）。
///
/// 160×600（ワイドスカイスクレイパー）の固定広告ユニットを表示する。
/// Flutter Web自体はCanvas/DOM描画のためAdSenseのJSが直接操作できる
/// `<ins class="adsbygoogle">`を扱えない。そのため`HtmlElementView`経由で
/// insタグをDOMへ直接埋め込み、隣接する`<script>`タグで
/// `(adsbygoogle = window.adsbygoogle || []).push({})`を発行して
/// AdSense側に描画を委ねる（AdSenseの標準的な埋め込み方法と同じ）。
/// AdSense本体のスクリプトタグ（`client=ca-pub-...`）はweb/index.htmlで
/// 読み込み済み。
///
/// 使用例:
/// ```dart
/// const AdPlaceholder()
/// ```
class AdPlaceholder extends StatelessWidget {
  const AdPlaceholder({super.key});

  /// 広告エリアの固定幅。
  static const double width = 240;

  static const String _adClient = 'ca-pub-1957279635987681';
  static const String _adSlot = '2814897412';
  static const double _adWidth = 160;
  static const double _adHeight = 600;
  static const String _viewType = 'jampaste-adsense-sidebar-160x600';

  static bool _viewFactoryRegistered = false;

  /// registerViewFactory自体はアプリ全体で一度だけ呼べばよい。
  /// 実際に新しいinsタグ・広告リクエストを発行するのは、ここで登録する
  /// ファクトリー関数（`HtmlElementView`が生成されるたびに呼ばれる）の役割。
  static void _ensureViewFactoryRegistered() {
    if (_viewFactoryRegistered) return;
    _viewFactoryRegistered = true;

    ui_web.platformViewRegistry.registerViewFactory(_viewType, (int viewId) {
      final ins = web.HTMLModElement.ins()
        ..className = 'adsbygoogle'
        ..style.display = 'block'
        ..style.width = '${_adWidth.toInt()}px'
        ..style.height = '${_adHeight.toInt()}px';
      ins.setAttribute('data-ad-client', _adClient);
      ins.setAttribute('data-ad-slot', _adSlot);

      final script = web.HTMLScriptElement()
        ..text = '(adsbygoogle = window.adsbygoogle || []).push({});';

      // Platform Viewのルート要素自体にサイズを明示しないと、Flutter
      // エンジンが「サイズ不明」の警告を出したうえで100%にフォールバック
      // する。Flutter側（SizedBoxで160x600に固定済み）のスロットいっぱいに
      // 広げたいので、明示的に100%を指定して警告を解消する。
      return web.HTMLDivElement()
        ..style.display = 'block'
        ..style.width = '100%'
        ..style.height = '100%'
        ..append(ins)
        ..append(script);
    });
  }

  @override
  Widget build(BuildContext context) {
    _ensureViewFactoryRegistered();
    final theme = Theme.of(context);

    return Container(
      width: width,
      alignment: Alignment.topCenter,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(
          left: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
      ),
      child: const SizedBox(
        width: _adWidth,
        height: _adHeight,
        child: HtmlElementView(viewType: _viewType),
      ),
    );
  }
}
