import '../../models/folder.dart';
import '../interfaces/folder_repository.dart';

class MockFolderRepository implements FolderRepository {
  final List<Folder> _folders = [
    Folder(
      id: 'folder-1',
      ownerId: 'mock-user-1',
      name: '実験',
      createdAt: DateTime(2026, 1, 1),
    ),
    Folder(
      id: 'folder-2',
      ownerId: 'mock-user-1',
      name: '研究',
      createdAt: DateTime(2026, 1, 2),
    ),
    Folder(
      id: 'folder-3',
      ownerId: 'mock-user-1',
      name: '開発',
      shareId: 'share-abc123',
      createdAt: DateTime(2026, 1, 3),
    ),
  ];

  @override
  Future<List<Folder>> fetchAll(String ownerId) async {
    return _folders.where((f) => f.ownerId == ownerId).toList();
  }

  @override
  Future<Folder?> fetchByShareId(String shareId) async {
    for (final folder in _folders) {
      if (folder.shareId == shareId) return folder;
    }
    return null;
  }

  @override
  Future<Folder> create(Folder folder) async {
    _folders.add(folder);
    return folder;
  }

  @override
  Future<void> update(Folder folder) async {
    final index = _folders.indexWhere((f) => f.id == folder.id);
    if (index != -1) {
      _folders[index] = folder;
    }
  }

  @override
  Future<void> delete(String id) async {
    _folders.removeWhere((f) => f.id == id);
  }
}
