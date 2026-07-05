import '../../models/folder.dart';

abstract class FolderRepository {
  Future<List<Folder>> fetchAll(String ownerId);

  Future<Folder> create(Folder folder);

  Future<void> update(Folder folder);

  Future<void> delete(String id);
}
