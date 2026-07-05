import '../../models/folder.dart';

abstract class FolderRepository {
  Future<List<Folder>> fetchAll(String ownerId);

  /// 共有リンクからのアクセス（将来の共有機能）で使用する想定。
  /// 該当するFolderが存在しない場合はnullを返す。
  Future<Folder?> fetchByShareId(String shareId);

  Future<Folder> create(Folder folder);

  Future<void> update(Folder folder);

  Future<void> delete(String id);
}
