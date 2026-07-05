import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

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
      builder: (context, state) => const HomePage(),
    ),
    GoRoute(
      path: '/login',
      builder: (context, state) =>
          const _PlaceholderScreen(label: 'ログイン画面（仮）'),
    ),
    GoRoute(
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
