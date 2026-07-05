import 'package:cloud_firestore/cloud_firestore.dart';

import '../../models/folder.dart';
import '../interfaces/folder_repository.dart';
import 'firestore_converters.dart';

/// FolderRepositoryのFirestore実装。
///
/// `folders` コレクション（トップレベル、サブコレクションではない）に
/// 対してCRUDを行う。ドキュメントIDはFirestoreの自動生成IDを使用し、
/// モデルのidフィールドにも同じ値を保存する。
class FirebaseFolderRepository implements FolderRepository {
  FirebaseFolderRepository(this._firestore);

  final FirebaseFirestore _firestore;

  static const _dateTimeKeys = ['createdAt'];

  CollectionReference<Map<String, dynamic>> get _collection =>
      _firestore.collection('folders');

  Folder _fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = convertTimestampsToDateTimes(doc.data()!, _dateTimeKeys);
    // ドキュメントID（doc.id）を正としてidフィールドに反映する
    // （データ側のidフィールドがずれていた場合の防御）。
    return Folder.fromJson({...data, 'id': doc.id});
  }

  @override
  Future<List<Folder>> fetchAll(String ownerId) async {
    final snapshot = await _collection
        .where('ownerId', isEqualTo: ownerId)
        .get();
    return snapshot.docs.map(_fromDoc).toList();
  }

  @override
  Future<Folder?> fetchByShareId(String shareId) async {
    final snapshot = await _collection
        .where('shareId', isEqualTo: shareId)
        .limit(1)
        .get();
    if (snapshot.docs.isEmpty) return null;
    return _fromDoc(snapshot.docs.first);
  }

  @override
  Future<Folder> create(Folder folder) async {
    final docRef = _collection.doc();
    final withId = folder.copyWith(id: docRef.id);
    await docRef.set(
      convertDateTimesToTimestamps(withId.toJson(), _dateTimeKeys),
    );
    return withId;
  }

  @override
  Future<void> update(Folder folder) async {
    await _collection
        .doc(folder.id)
        .update(convertDateTimesToTimestamps(folder.toJson(), _dateTimeKeys));
  }

  @override
  Future<void> delete(String id) async {
    await _collection.doc(id).delete();
  }
}
