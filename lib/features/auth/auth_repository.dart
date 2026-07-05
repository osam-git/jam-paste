import 'package:firebase_auth/firebase_auth.dart';

/// FirebaseAuthに対する認証処理をまとめたRepository。
///
/// このアプリでは「ログイン画面を挟んでユーザーに選ばせる」方式は採らず、
/// 未認証時は画面を見せずに自動で匿名ログインする。Googleアカウントとの
/// 連携（[linkWithGoogle]）は、共有ボタン押下時などピンポイントの場面での
/// み促す。
class AuthRepository {
  AuthRepository(this._firebaseAuth);

  final FirebaseAuth _firebaseAuth;

  /// FirebaseAuthのユーザー状態変化を公開する。
  ///
  /// authStateChanges()はサインイン/サインアウトの遷移でのみ発火し、
  /// 匿名ユーザーへのGoogleアカウント連携（uidは変わらずisAnonymous等の
  /// プロパティだけが変わるケース）では発火しないことがある。Sidebar下部の
  /// アカウント情報を連携完了の瞬間に確実に更新するため、プロフィール変更
  /// も含めて発火するuserChanges()を使う。
  Stream<User?> get authStateChanges => _firebaseAuth.userChanges();

  /// アプリ起動時、未認証の場合に自動的に呼ばれる。
  Future<User> signInAnonymously() async {
    final credential = await _firebaseAuth.signInAnonymously();
    final user = credential.user;
    if (user == null) {
      throw FirebaseAuthException(
        code: 'null-user',
        message: '匿名ログインに失敗しました',
      );
    }
    return user;
  }

  /// 現在の（匿名）ユーザーにGoogleアカウントをポップアップで連携する。
  ///
  /// 一度Google連携→サインアウト→別の（新しい）匿名アカウントから同じ
  /// Googleアカウントに再度連携しようとすると、そのGoogleアカウントは
  /// 既に以前のアカウントに紐づいているため
  /// `credential-already-in-use`で失敗する。その場合は「連携」ではなく
  /// 「その既存アカウントへのサインイン」として扱うことで、以前と同じ
  /// アカウントに正しくログインし直せるようにする。
  ///
  /// それ以外の理由での失敗は、エラーを呼び出し元に伝播させる。
  Future<User?> linkWithGoogle() async {
    final user = _firebaseAuth.currentUser;
    if (user == null) {
      throw FirebaseAuthException(
        code: 'no-current-user',
        message: '現在ログイン中のユーザーが見つかりません',
      );
    }

    try {
      final credential = await user.linkWithPopup(GoogleAuthProvider());
      return credential.user;
    } on FirebaseAuthException catch (e) {
      final existingCredential = e.credential;
      if (e.code == 'credential-already-in-use' && existingCredential != null) {
        final signInResult = await _firebaseAuth.signInWithCredential(
          existingCredential,
        );
        return signInResult.user;
      }
      rethrow;
    }
  }

  Future<void> signOut() => _firebaseAuth.signOut();

  /// user.isAnonymousを返すヘルパー。
  ///
  /// staticメソッドとして、AuthRepositoryのインスタンス（＝FirebaseAuthへの
  /// 依存）なしで呼び出せるようにしている。
  static bool isAnonymous(User? user) => user?.isAnonymous ?? false;
}
