import '../../models/page_model.dart';

abstract class PageRepository {
  Future<List<PageModel>> fetchAllByWorkspace(String workspaceId);

  Future<PageModel> create(PageModel page);

  Future<void> update(PageModel page);

  Future<void> delete(String id);
}
