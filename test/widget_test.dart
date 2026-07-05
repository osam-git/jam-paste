import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jam_paste/features/ad_area/ad_placeholder.dart';
import 'package:jam_paste/features/auth/auth_state_provider.dart';
import 'package:jam_paste/features/sidebar/sidebar.dart';

import 'package:jam_paste/main.dart';

import 'helpers/fake_user.dart';

void main() {
  testWidgets('起動時に3カラムのメイン画面が表示される', (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          // Mock RepositoryのダミーデータはownerId='mock-user-1'固定のため、
          // 既存のFolder表示を検証できるようFake Userのuidも合わせる。
          authStateChangesProvider.overrideWith(
            (ref) => Stream.value(FakeUser(uid: 'mock-user-1')),
          ),
        ],
        child: const JamPasteApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(Sidebar), findsOneWidget);
    expect(find.byType(AdPlaceholder), findsOneWidget);
    expect(find.text('実験'), findsOneWidget);
  });
}
