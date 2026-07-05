import '../../models/page_model.dart';
import '../interfaces/page_repository.dart';

class MockPageRepository implements PageRepository {
  final List<PageModel> _pages = [
    PageModel(
      id: 'page-1',
      folderId: 'folder-1',
      title: 'プロンプト',
      order: 0,
      createdAt: DateTime(2026, 1, 1),
    ),
    PageModel(
      id: 'page-2',
      folderId: 'folder-1',
      title: 'クイックメモ',
      order: 1,
      createdAt: DateTime(2026, 1, 2),
    ),
    PageModel(
      id: 'page-3',
      folderId: 'folder-2',
      title: '文献ノート',
      order: 0,
      createdAt: DateTime(2026, 1, 3),
    ),
    PageModel(
      id: 'page-4',
      folderId: 'folder-3',
      title: 'スニペット集',
      order: 0,
      createdAt: DateTime(2026, 1, 4),
    ),
  ];

  @override
  Future<List<PageModel>> fetchAllByFolder(String folderId) async {
    return _pages.where((p) => p.folderId == folderId).toList();
  }

  @override
  Future<PageModel> create(PageModel page) async {
    _pages.add(page);
    return page;
  }

  @override
  Future<void> update(PageModel page) async {
    final index = _pages.indexWhere((p) => p.id == page.id);
    if (index != -1) {
      _pages[index] = page;
    }
  }

  @override
  Future<void> delete(String id) async {
    _pages.removeWhere((p) => p.id == id);
  }
}
