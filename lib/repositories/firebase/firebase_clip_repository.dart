import 'package:cloud_firestore/cloud_firestore.dart';

import '../../models/clip_model.dart';
import '../interfaces/clip_repository.dart';
import 'firestore_converters.dart';

/// ClipRepositoryのFirestore実装。
///
/// `clips` コレクション（トップレベル、サブコレクションではない）に
/// 対してCRUDを行う。ドキュメントIDはFirestoreの自動生成IDを使用し、
/// モデルのidフィールドにも同じ値を保存する。
///
/// ソートはFirestoreの`orderBy`ではなくクライアント側（Dart側）で行う。
/// 複合インデックス作成を別途必要としないための設計（[FirebasePageRepository]
/// と同様）。
class FirebaseClipRepository implements ClipRepository {
  FirebaseClipRepository(this._firestore);

  final FirebaseFirestore _firestore;

  static const _dateTimeKeys = ['createdAt', 'updatedAt'];

  CollectionReference<Map<String, dynamic>> get _collection =>
      _firestore.collection('clips');

  ClipModel _fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = convertTimestampsToDateTimes(doc.data()!, _dateTimeKeys);
    return ClipModel.fromJson({...data, 'id': doc.id});
  }

  @override
  Future<List<ClipModel>> fetchAllByPage(String pageId) async {
    final snapshot = await _collection
        .where('pageId', isEqualTo: pageId)
        .get();
    final clips = snapshot.docs.map(_fromDoc).toList();
    // 新しい順（createdAt降順）。
    clips.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return clips;
  }

  @override
  Future<ClipModel> create(ClipModel clip) async {
    final docRef = _collection.doc();
    final withId = clip.copyWith(id: docRef.id);
    await docRef.set(
      convertDateTimesToTimestamps(withId.toJson(), _dateTimeKeys),
    );
    return withId;
  }

  @override
  Future<void> update(ClipModel clip) async {
    await _collection
        .doc(clip.id)
        .update(convertDateTimesToTimestamps(clip.toJson(), _dateTimeKeys));
  }

  @override
  Future<void> delete(String id) async {
    await _collection.doc(id).delete();
  }
}
