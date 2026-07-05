import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jam_paste/features/ad_area/ad_placeholder.dart';
import 'package:jam_paste/features/auth/auth_state_provider.dart';
import 'package:jam_paste/features/sidebar/sidebar.dart';
import 'package:jam_paste/providers/repository_providers.dart';
import 'package:jam_paste/repositories/mock/mock_clip_repository.dart';
import 'package:jam_paste/repositories/mock/mock_folder_repository.dart';
import 'package:jam_paste/repositories/mock/mock_page_repository.dart';

import 'package:jam_paste/main.dart';

import 'helpers/fake_user.dart';

void main() {
  testWidgets('起動時に3カラムのメイン画面が表示される', (WidgetTester tester) async {
    // HomePageは幅の判定にMediaQueryを使うため、setSurfaceSizeではなく
    // view.physicalSizeを設定する必要がある。
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          // Mock RepositoryのダミーデータはownerId='mock-user-1'固定のため、
          // 既存のFolder表示を検証できるようFake Userのuidも合わせる。
          authStateChangesProvider.overrideWith(
            (ref) => Stream.value(FakeUser(uid: 'mock-user-1')),
          ),
          // 実際のFirestoreには接続せず、Mock実装で検証する。
          folderRepositoryProvider.overrideWithValue(MockFolderRepository()),
          pageRepositoryProvider.overrideWithValue(MockPageRepository()),
          clipRepositoryProvider.overrideWithValue(MockClipRepository()),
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
