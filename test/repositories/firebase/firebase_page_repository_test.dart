import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jam_paste/models/page_model.dart';
import 'package:jam_paste/repositories/firebase/firebase_page_repository.dart';

void main() {
  test('createで自動生成されたIDがpage.idに反映され、fetchAllByFolderで取得できる', () async {
    final repository = FirebasePageRepository(FakeFirebaseFirestore());
    const folderId = 'folder-test-1';

    final created = await repository.create(
      PageModel(
        id: '',
        folderId: folderId,
        title: 'テストページ',
        order: 0,
        createdAt: DateTime(2026, 1, 1),
      ),
    );

    expect(created.id, isNotEmpty);

    final pages = await repository.fetchAllByFolder(folderId);
    expect(pages, hasLength(1));
    expect(pages.first.id, created.id);
    expect(pages.first.title, 'テストページ');
  });

  test('fetchAllByFolderはorder昇順でソートされて返る', () async {
    final repository = FirebasePageRepository(FakeFirebaseFirestore());
    const folderId = 'folder-test-1';

    await repository.create(
      PageModel(
        id: '',
        folderId: folderId,
        title: '3番目',
        order: 2,
        createdAt: DateTime(2026, 1, 1),
      ),
    );
    await repository.create(
      PageModel(
        id: '',
        folderId: folderId,
        title: '1番目',
        order: 0,
        createdAt: DateTime(2026, 1, 2),
      ),
    );
    await repository.create(
      PageModel(
        id: '',
        folderId: folderId,
        title: '2番目',
        order: 1,
        createdAt: DateTime(2026, 1, 3),
      ),
    );

    final pages = await repository.fetchAllByFolder(folderId);
    expect(pages.map((p) => p.title).toList(), ['1番目', '2番目', '3番目']);
  });

  test('updateでタイトルを更新できる', () async {
    final repository = FirebasePageRepository(FakeFirebaseFirestore());
    final created = await repository.create(
      PageModel(
        id: '',
        folderId: 'folder-test-1',
        title: '元のタイトル',
        order: 0,
        createdAt: DateTime(2026, 1, 1),
      ),
    );

    await repository.update(created.copyWith(title: 'リネーム後'));

    final pages = await repository.fetchAllByFolder('folder-test-1');
    expect(pages.single.title, 'リネーム後');
  });

  test('deleteでPageが削除される', () async {
    final repository = FirebasePageRepository(FakeFirebaseFirestore());
    final created = await repository.create(
      PageModel(
        id: '',
        folderId: 'folder-test-1',
        title: 'テストページ',
        order: 0,
        createdAt: DateTime(2026, 1, 1),
      ),
    );

    await repository.delete(created.id);

    final pages = await repository.fetchAllByFolder('folder-test-1');
    expect(pages, isEmpty);
  });
}
