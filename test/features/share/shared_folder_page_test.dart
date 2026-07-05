import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jam_paste/features/auth/auth_state_provider.dart';
import 'package:jam_paste/features/share/shared_folder_page.dart';
import 'package:jam_paste/providers/repository_providers.dart';
import 'package:jam_paste/repositories/mock/mock_clip_repository.dart';
import 'package:jam_paste/repositories/mock/mock_folder_repository.dart';
import 'package:jam_paste/repositories/mock/mock_page_repository.dart';

import '../../helpers/fake_user.dart';

void main() {
  overrides() => [
    authStateChangesProvider.overrideWith(
      (ref) => Stream.value(FakeUser(uid: 'visitor-uid')),
    ),
    folderRepositoryProvider.overrideWithValue(MockFolderRepository()),
    pageRepositoryProvider.overrideWithValue(MockPageRepository()),
    clipRepositoryProvider.overrideWithValue(MockClipRepository()),
  ];

  testWidgets('shareIdに一致するFolderがあれば、Page一覧が表示される', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: overrides(),
        child: const MaterialApp(
          home: SharedFolderPage(shareId: 'share-abc123'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('開発'), findsWidgets);
    expect(find.text('スニペット集'), findsOneWidget);
  });

  testWidgets('存在しないshareIdの場合、無効リンク画面が表示される', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: overrides(),
        child: const MaterialApp(
          home: SharedFolderPage(shareId: 'no-such-id'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('このリンクは無効です'), findsOneWidget);
  });
}
