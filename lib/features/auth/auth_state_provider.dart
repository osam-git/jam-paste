import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'auth_repository.dart';

/// AuthRepositoryのインスタンスを提供する。
///
/// Auth関連のProviderをこの1ファイルに集約するため、他のfeatureのように
/// providers/repository_providers.dart には置いていない。
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(FirebaseAuth.instance);
});

/// FirebaseAuthの認証状態をそのまま公開するStreamProvider。
///
/// 起動直後の一瞬はAsyncLoading、その後は匿名 or Googleログイン済みの
/// Userを持ったAsyncDataになる（signInAnonymously完了までの間はnullを
/// 含むAsyncDataになりうる）。
final authStateChangesProvider = StreamProvider<User?>((ref) {
  return ref.watch(authRepositoryProvider).authStateChanges;
});

/// アプリ起動時、authStateChangesProviderがnull（未認証）であれば
/// 自動的に匿名ログインを実行する。
///
/// [AuthGate] 等でwatchされることで有効化される副作用専用のProvider。
/// 実行中フラグにより、二重にsignInAnonymously()が呼ばれることを防ぐ。
final autoAnonymousSignInProvider = Provider<void>((ref) {
  var isSigningIn = false;

  ref.listen<AsyncValue<User?>>(
    authStateChangesProvider,
    (previous, next) {
      final user = next.value;
      if (next.isLoading || user != null || isSigningIn) return;

      isSigningIn = true;
      // signInAnonymously()が失敗した場合（ネットワーク不調、Firebase側の
      // 一時的な問題等）に、キャッチせずに投げっぱなしにすると「Uncaught
      // Error」としてブラウザのコンソールに伝播してしまう。ここで確実に
      // 拾い、isSigningInをリセットして次回のリトライ（authStateChangesの
      // 再発火時）を可能にする。
      () async {
        try {
          await ref.read(authRepositoryProvider).signInAnonymously();
        } catch (error) {
          debugPrint('自動匿名ログインに失敗しました: $error');
        } finally {
          isSigningIn = false;
        }
      }();
    },
    fireImmediately: true,
  );
});
