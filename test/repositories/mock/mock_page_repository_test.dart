import 'package:flutter_test/flutter_test.dart';
import 'package:jam_paste/models/page_model.dart';
import 'package:jam_paste/repositories/mock/mock_page_repository.dart';

void main() {
  test('追加したPageが取得でき、削除後は取得できなくなる', () async {
    final repository = MockPageRepository();
    const workspaceId = 'workspace-test-1';

    final created = await repository.create(
      PageModel(
        id: 'page-test-1',
        workspaceId: workspaceId,
        title: 'テストページ',
        order: 0,
        createdAt: DateTime(2026, 1, 1),
      ),
    );

    var pages = await repository.fetchAllByWorkspace(workspaceId);
    expect(pages, contains(created));

    await repository.delete(created.id);

    pages = await repository.fetchAllByWorkspace(workspaceId);
    expect(pages, isNot(contains(created)));
  });
}
