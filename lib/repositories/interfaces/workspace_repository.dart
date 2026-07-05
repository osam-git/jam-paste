import '../../models/workspace.dart';

abstract class WorkspaceRepository {
  Future<List<Workspace>> fetchAll(String ownerId);

  Future<Workspace> create(Workspace workspace);

  Future<void> update(Workspace workspace);

  Future<void> delete(String id);
}
