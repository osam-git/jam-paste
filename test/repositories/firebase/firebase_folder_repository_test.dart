import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jam_paste/models/folder.dart';
import 'package:jam_paste/repositories/firebase/firebase_folder_repository.dart';

void main() {
  test('createで自動生成されたIDがfolder.idに反映され、fetchAllで取得できる', () async {
    final repository = FirebaseFolderRepository(FakeFirebaseFirestore());
    const ownerId = 'test-owner';

    final created = await repository.create(
      Folder(
        id: '',
        ownerId: ownerId,
        name: 'テストフォルダ',
        createdAt: DateTime(2026, 1, 1),
      ),
    );

    expect(created.id, isNotEmpty);

    final folders = await repository.fetchAll(ownerId);
    expect(folders, hasLength(1));
    expect(folders.first.id, created.id);
    expect(folders.first.name, 'テストフォルダ');
    expect(folders.first.createdAt, DateTime(2026, 1, 1));
  });

  test('別のownerIdのFolderはfetchAllに含まれない', () async {
    final repository = FirebaseFolderRepository(FakeFirebaseFirestore());

    await repository.create(
      Folder(
        id: '',
        ownerId: 'owner-a',
        name: 'Aのフォルダ',
        createdAt: DateTime(2026, 1, 1),
      ),
    );
    await repository.create(
      Folder(
        id: '',
        ownerId: 'owner-b',
        name: 'Bのフォルダ',
        createdAt: DateTime(2026, 1, 1),
      ),
    );

    final foldersOfA = await repository.fetchAll('owner-a');
    expect(foldersOfA, hasLength(1));
    expect(foldersOfA.first.name, 'Aのフォルダ');
  });

  test('updateで名前を更新できる', () async {
    final repository = FirebaseFolderRepository(FakeFirebaseFirestore());
    final created = await repository.create(
      Folder(
        id: '',
        ownerId: 'test-owner',
        name: '元の名前',
        createdAt: DateTime(2026, 1, 1),
      ),
    );

    await repository.update(created.copyWith(name: 'リネーム後'));

    final folders = await repository.fetchAll('test-owner');
    expect(folders.single.name, 'リネーム後');
  });

  test('deleteでFolderが削除される', () async {
    final repository = FirebaseFolderRepository(FakeFirebaseFirestore());
    final created = await repository.create(
      Folder(
        id: '',
        ownerId: 'test-owner',
        name: 'テストフォルダ',
        createdAt: DateTime(2026, 1, 1),
      ),
    );

    await repository.delete(created.id);

    final folders = await repository.fetchAll('test-owner');
    expect(folders, isEmpty);
  });

  test('fetchByShareIdでshareIdに一致するFolderを取得できる。無ければnull', () async {
    final repository = FirebaseFolderRepository(FakeFirebaseFirestore());
    await repository.create(
      Folder(
        id: '',
        ownerId: 'test-owner',
        name: '共有フォルダ',
        shareId: 'share-xyz',
        createdAt: DateTime(2026, 1, 1),
      ),
    );

    final found = await repository.fetchByShareId('share-xyz');
    expect(found, isNotNull);
    expect(found!.name, '共有フォルダ');

    final notFound = await repository.fetchByShareId('no-such-share-id');
    expect(notFound, isNull);
  });
}
