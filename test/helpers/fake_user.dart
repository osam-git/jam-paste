import 'package:firebase_auth/firebase_auth.dart';
import 'package:mocktail/mocktail.dart';

/// テストで使う、firebase_authのUserの最小限のFake実装。
///
/// Userは公開コンストラクタを持たないため、mocktailのFakeを利用して
/// 必要なプロパティ（uid/isAnonymous/displayName/email）だけを
/// オーバーライドする。それ以外のメンバーを呼び出すとエラーになる。
class FakeUser extends Fake implements User {
  FakeUser({
    required this.uid,
    this.isAnonymous = true,
    this.displayName,
    this.email,
  });

  @override
  final String uid;

  @override
  final bool isAnonymous;

  @override
  final String? displayName;

  @override
  final String? email;
}
