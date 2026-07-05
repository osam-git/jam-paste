import '../../models/page_model.dart';

abstract class PageRepository {
  Future<List<PageModel>> fetchAllByFolder(String folderId);

  Future<PageModel> create(PageModel page);

  Future<void> update(PageModel page);

  Future<void> delete(String id);
}
