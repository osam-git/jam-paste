import 'package:flutter/material.dart';

import '../../core/constants/app_spacing.dart';
import '../ad_area/ad_placeholder.dart';
import '../clip_card/clip_card_list.dart';
import '../header/header.dart';
import '../paste_area/clipboard_paste_listener.dart';
import '../paste_area/paste_area.dart';
import '../search/search_bar.dart';
import '../sidebar/sidebar.dart';

/// アプリのメイン画面（"/"ルート）。
///
/// 左からSidebar・メインコンテンツ（Header／検索バー／ペーストエリア／
/// ClipCard一覧）・広告エリアの3カラムで構成する。広告エリアはPC幅を
/// 前提としており、画面幅が[_adAreaBreakpoint]未満の場合は非表示になる
/// （本格的なモバイル対応は別フェーズで行う）。
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  /// この幅未満では広告エリア（右カラム）を非表示にする。
  static const double _adAreaBreakpoint = 1024;

  @override
  Widget build(BuildContext context) {
    // LayoutBuilderは使わない。LayoutBuilderのbuilderはレイアウトフェーズ中に
    // 実行されるため、その中でSidebar（Riverpodのproviderをwatchする）を
    // 構築すると、providerの非同期処理がレイアウトフェーズ中に解決した際に
    // Flutterのビルド/レイアウトの整合性ルールと衝突し、
    // 「setState() or markNeedsBuild() called during build」が発生しうる。
    // MediaQueryは通常のビルドフェーズで評価されるため、この問題を避けられる。
    final showAdArea = MediaQuery.sizeOf(context).width >= _adAreaBreakpoint;

    return Scaffold(
      body: ClipboardPasteListener(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Sidebar(),
            const Expanded(child: _MainContent()),
            if (showAdArea) const AdPlaceholder(),
          ],
        ),
      ),
    );
  }
}

class _MainContent extends StatelessWidget {
  const _MainContent();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Header(),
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
