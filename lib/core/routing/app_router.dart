import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/auth_gate.dart';
import '../../features/home/home_page.dart';
import '../dev_preview/clip_card_preview_page.dart';
import '../dev_preview/component_preview_page.dart';
import '../dev_preview/main_content_preview_page.dart';
import '../dev_preview/sidebar_preview_page.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      // 認証（匿名 or Google）完了までは、AuthGateが一瞬のローディングを
      // 表示する。ログイン画面は表示しない方針のため"/login"ルートは
      // 廃止した。
      builder: (context, state) => const AuthGate(child: HomePage()),
    ),
    GoRoute(
      // 共有URLを知っている人なら誰でもアクセスできる必要があるため、
      // 認証状態に関わらず常に許可する（AuthGateでラップしない）。
      path: '/share/:shareId',
      builder: (context, state) {
        final shareId = state.pathParameters['shareId'];
        return _PlaceholderScreen(label: '共有ページ（仮）\nshareId: $shareId');
      },
    ),
    // 開発用: 共通部品の見た目を確認するためのルート。
    // 本番リリース前にこのルートと component_preview_page.dart を削除すること。
    GoRoute(
      path: '/dev/components',
      builder: (context, state) => const ComponentPreviewPage(),
    ),
    // 開発用: Sidebarの見た目・動作を確認するためのルート。
    // 本番リリース前にこのルートと sidebar_preview_page.dart を削除すること。
    GoRoute(
      path: '/dev/sidebar',
      builder: (context, state) => const SidebarPreviewPage(),
    ),
    // 開発用: Header・検索バー・ペーストエリアの見た目を確認するためのルート。
    // 本番リリース前にこのルートと main_content_preview_page.dart を削除すること。
    GoRoute(
      path: '/dev/main-content',
      builder: (context, state) => const MainContentPreviewPage(),
    ),
    // 開発用: ClipCard・ClipCardListの見た目・動作を確認するためのルート。
    // 本番リリース前にこのルートと clip_card_preview_page.dart を削除すること。
    GoRoute(
      path: '/dev/clip-cards',
      builder: (context, state) => const ClipCardPreviewPage(),
    ),
  ],
);

class _PlaceholderScreen extends StatelessWidget {
  const _PlaceholderScreen({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Text(label, textAlign: TextAlign.center),
      ),
    );
  }
}
