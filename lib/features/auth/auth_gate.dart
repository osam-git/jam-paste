import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../sidebar/sample_data_seeder.dart';
import 'auth_state_provider.dart';

/// 認証（匿名 or Google）が完了するまでの間、一瞬のローディング画面を
/// 表示するゲート。
///
/// このアプリは「ログイン画面を挟んでユーザーに選ばせる」方式を採らない
/// ため、ここで表示するのはログイン画面ではなくローディングのみ。裏側では
/// [autoAnonymousSignInProvider] をwatchすることで、未認証時の自動匿名
/// ログインを有効化している。
///
/// [sampleFolderAutoSeedProvider] の起動は動作確認用の一時的な仕組み
/// （詳細はsample_data_seeder.dartのコメントを参照）。
///
/// 使用例:
/// ```dart
/// AuthGate(child: const HomePage())
/// ```
class AuthGate extends ConsumerWidget {
  const AuthGate({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 起動時の自動匿名ログインを有効化する。
    ref.watch(autoAnonymousSignInProvider);
    // ⚠️ 動作確認用の一時的な仕組み（詳細はsample_data_seeder.dart参照）。
    ref.watch(sampleFolderAutoSeedProvider);

    final authState = ref.watch(authStateChangesProvider);
    final user = authState.value;

    if (authState.isLoading || user == null) {
      return const _AuthLoadingScreen();
    }
    return child;
  }
}

class _AuthLoadingScreen extends StatelessWidget {
  const _AuthLoadingScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}
