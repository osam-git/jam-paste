import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) =>
          const _PlaceholderScreen(label: 'ホーム画面（仮）'),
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
