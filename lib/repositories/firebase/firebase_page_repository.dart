import 'package:cloud_firestore/cloud_firestore.dart';

import '../../models/page_model.dart';
import '../interfaces/page_repository.dart';
import 'firestore_converters.dart';

/// PageRepositoryのFirestore実装。
///
/// `pages` コレクション（トップレベル、サブコレクションではない）に
/// 対してCRUDを行う。ドキュメントIDはFirestoreの自動生成IDを使用し、
/// モデルのidフィールドにも同じ値を保存する。
///
/// ソートはFirestoreの`orderBy`ではなくクライアント側（Dart側）で行う。
/// `where('folderId', ...).orderBy('order')` は等価フィルタと異なる
/// フィールドでのソートの組み合わせとなり、Firestoreの複合インデックス
/// 作成が別途必要になるため、それを避ける狙い。
class FirebasePageRepository implements PageRepository {
  FirebasePageRepository(this._firestore);

  final FirebaseFirestore _firestore;

  static const _dateTimeKeys = ['createdAt'];

  CollectionReference<Map<String, dynamic>> get _collection =>
      _firestore.collection('pages');

  PageModel _fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = convertTimestampsToDateTimes(doc.data()!, _dateTimeKeys);
    return PageModel.fromJson({...data, 'id': doc.id});
  }

  @override
  Future<List<PageModel>> fetchAllByFolder(String folderId) async {
    final snapshot = await _collection
        .where('folderId', isEqualTo: folderId)
        .get();
    final pages = snapshot.docs.map(_fromDoc).toList();
    pages.sort((a, b) => a.order.compareTo(b.order));
    return pages;
  }

  @override
  Future<PageModel> create(PageModel page) async {
    final docRef = _collection.doc();
    final withId = page.copyWith(id: docRef.id);
    await docRef.set(
      convertDateTimesToTimestamps(withId.toJson(), _dateTimeKeys),
    );
    return withId;
  }

  @override
  Future<void> update(PageModel page) async {
    await _collection
        .doc(page.id)
        .update(convertDateTimesToTimestamps(page.toJson(), _dateTimeKeys));
  }

  @override
  Future<void> delete(String id) async {
    await _collection.doc(id).delete();
  }
}
