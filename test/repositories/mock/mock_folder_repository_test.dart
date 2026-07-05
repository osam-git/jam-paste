import 'package:flutter_test/flutter_test.dart';
import 'package:jam_paste/models/folder.dart';
import 'package:jam_paste/repositories/mock/mock_folder_repository.dart';

void main() {
  test('追加したFolderが取得でき、削除後は取得できなくなる', () async {
    final repository = MockFolderRepository();
    const ownerId = 'test-owner';

    final created = await repository.create(
      Folder(
        id: 'folder-test-1',
        ownerId: ownerId,
        name: 'テストフォルダ',
        createdAt: DateTime(2026, 1, 1),
      ),
    );

    var folders = await repository.fetchAll(ownerId);
    expect(folders, contains(created));

    await repository.delete(created.id);

    folders = await repository.fetchAll(ownerId);
    expect(folders, isNot(contains(created)));
  });
}
