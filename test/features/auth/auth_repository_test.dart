import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jam_paste/features/auth/auth_repository.dart';
import 'package:mocktail/mocktail.dart';

class MockFirebaseAuth extends Mock implements FirebaseAuth {}

class MockUser extends Mock implements User {}

class MockUserCredential extends Mock implements UserCredential {}

class FakeAuthCredential extends Fake implements AuthCredential {}

class FakeAuthProvider extends Fake implements AuthProvider {}

void main() {
  setUpAll(() {
    registerFallbackValue(FakeAuthProvider());
  });

  test(
    'linkWithGoogleがcredential-already-in-useで失敗した場合、'
    '既存アカウントへサインインし直す',
    () async {
      final mockAuth = MockFirebaseAuth();
      final anonymousUser = MockUser();
      final existingUser = MockUser();
      final signInResult = MockUserCredential();
      final existingCredential = FakeAuthCredential();

      when(() => mockAuth.currentUser).thenReturn(anonymousUser);
      when(() => anonymousUser.linkWithPopup(any())).thenThrow(
        FirebaseAuthException(
          code: 'credential-already-in-use',
          credential: existingCredential,
        ),
      );
      when(
        () => mockAuth.signInWithCredential(existingCredential),
      ).thenAnswer((_) async => signInResult);
      when(() => signInResult.user).thenReturn(existingUser);

      final repository = AuthRepository(mockAuth);
      final result = await repository.linkWithGoogle();

      expect(result, existingUser);
      verify(
        () => mockAuth.signInWithCredential(existingCredential),
      ).called(1);
    },
  );

  test('credential-already-in-use以外の失敗は呼び出し元にそのまま伝播する', () async {
    final mockAuth = MockFirebaseAuth();
    final anonymousUser = MockUser();

    when(() => mockAuth.currentUser).thenReturn(anonymousUser);
    when(() => anonymousUser.linkWithPopup(any())).thenThrow(
      FirebaseAuthException(code: 'popup-closed-by-user'),
    );

    final repository = AuthRepository(mockAuth);

    expect(
      () => repository.linkWithGoogle(),
      throwsA(
        isA<FirebaseAuthException>().having(
          (e) => e.code,
          'code',
          'popup-closed-by-user',
        ),
      ),
    );
  });

  test('currentUserがnullの場合はno-current-userで失敗する', () async {
    final mockAuth = MockFirebaseAuth();
    when(() => mockAuth.currentUser).thenReturn(null);

    final repository = AuthRepository(mockAuth);

    expect(
      () => repository.linkWithGoogle(),
      throwsA(
        isA<FirebaseAuthException>().having(
          (e) => e.code,
          'code',
          'no-current-user',
        ),
      ),
    );
  });
}
