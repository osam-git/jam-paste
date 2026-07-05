import '../../models/clip_model.dart';

abstract class ClipRepository {
  Future<List<ClipModel>> fetchAllByPage(String pageId);

  Future<ClipModel> create(ClipModel clip);

  Future<void> update(ClipModel clip);

  Future<void> delete(String id);
}
