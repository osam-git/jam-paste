import 'package:flutter_test/flutter_test.dart';
import 'package:jam_paste/models/workspace.dart';
import 'package:jam_paste/repositories/mock/mock_workspace_repository.dart';

void main() {
  test('追加したWorkspaceが取得でき、削除後は取得できなくなる', () async {
    final repository = MockWorkspaceRepository();
    const ownerId = 'test-owner';

    final created = await repository.create(
      Workspace(
        id: 'workspace-test-1',
        ownerId: ownerId,
        name: 'テストワークスペース',
        createdAt: DateTime(2026, 1, 1),
      ),
    );

    var workspaces = await repository.fetchAll(ownerId);
    expect(workspaces, contains(created));

    await repository.delete(created.id);

    workspaces = await repository.fetchAll(ownerId);
    expect(workspaces, isNot(contains(created)));
  });
}
