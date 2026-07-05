import '../../models/page_model.dart';
import '../interfaces/page_repository.dart';

class MockPageRepository implements PageRepository {
  final List<PageModel> _pages = [
    PageModel(
      id: 'page-1',
      workspaceId: 'workspace-1',
      title: '実験',
      order: 0,
      createdAt: DateTime(2026, 1, 1),
    ),
    PageModel(
      id: 'page-2',
      workspaceId: 'workspace-1',
      title: '研究',
      order: 1,
      createdAt: DateTime(2026, 1, 2),
    ),
    PageModel(
      id: 'page-3',
      workspaceId: 'workspace-1',
      title: '開発',
      order: 2,
      createdAt: DateTime(2026, 1, 3),
    ),
  ];

  @override
  Future<List<PageModel>> fetchAllByWorkspace(String workspaceId) async {
    return _pages.where((p) => p.workspaceId == workspaceId).toList();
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
