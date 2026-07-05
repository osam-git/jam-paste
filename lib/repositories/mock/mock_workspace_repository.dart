import '../../models/workspace.dart';
import '../interfaces/workspace_repository.dart';

class MockWorkspaceRepository implements WorkspaceRepository {
  final List<Workspace> _workspaces = [
    Workspace(
      id: 'workspace-1',
      ownerId: 'mock-user-1',
      name: '個人ワークスペース',
      createdAt: DateTime(2026, 1, 1),
    ),
    Workspace(
      id: 'workspace-2',
      ownerId: 'mock-user-1',
      name: 'チームワークスペース',
      shareId: 'share-abc123',
      createdAt: DateTime(2026, 1, 2),
    ),
    Workspace(
      id: 'workspace-3',
      ownerId: 'mock-user-2',
      name: 'ゲストワークスペース',
      createdAt: DateTime(2026, 1, 3),
    ),
  ];

  @override
  Future<List<Workspace>> fetchAll(String ownerId) async {
    return _workspaces.where((w) => w.ownerId == ownerId).toList();
  }

  @override
  Future<Workspace> create(Workspace workspace) async {
    _workspaces.add(workspace);
    return workspace;
  }

  @override
  Future<void> update(Workspace workspace) async {
    final index = _workspaces.indexWhere((w) => w.id == workspace.id);
    if (index != -1) {
      _workspaces[index] = workspace;
    }
  }

  @override
  Future<void> delete(String id) async {
    _workspaces.removeWhere((w) => w.id == id);
  }
}
