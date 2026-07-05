import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jam_paste/models/clip_model.dart';
import 'package:jam_paste/repositories/firebase/firebase_clip_repository.dart';

void main() {
  test('createで自動生成されたIDがclip.idに反映され、fetchAllByPageで取得できる', () async {
    final repository = FirebaseClipRepository(FakeFirebaseFirestore());
    const pageId = 'page-test-1';

    final created = await repository.create(
      ClipModel(
        id: '',
        pageId: pageId,
        title: 'テストクリップ',
        content: 'print("hello")',
        createdAt: DateTime(2026, 1, 1),
        updatedAt: DateTime(2026, 1, 1),
      ),
    );

    expect(created.id, isNotEmpty);

    final clips = await repository.fetchAllByPage(pageId);
    expect(clips, hasLength(1));
    expect(clips.first.id, created.id);
    expect(clips.first.content, 'print("hello")');
  });

  test('fetchAllByPageはcreatedAt降順（新しい順）でソートされて返る', () async {
    final repository = FirebaseClipRepository(FakeFirebaseFirestore());
    const pageId = 'page-test-1';

    await repository.create(
      ClipModel(
        id: '',
        pageId: pageId,
        title: '古いクリップ',
        content: 'old',
        createdAt: DateTime(2026, 1, 1),
        updatedAt: DateTime(2026, 1, 1),
      ),
    );
    await repository.create(
      ClipModel(
        id: '',
        pageId: pageId,
        title: '新しいクリップ',
        content: 'new',
        createdAt: DateTime(2026, 1, 3),
        updatedAt: DateTime(2026, 1, 3),
      ),
    );
    await repository.create(
      ClipModel(
        id: '',
        pageId: pageId,
        title: '中間のクリップ',
        content: 'mid',
        createdAt: DateTime(2026, 1, 2),
        updatedAt: DateTime(2026, 1, 2),
      ),
    );

    final clips = await repository.fetchAllByPage(pageId);
    expect(
      clips.map((c) => c.title).toList(),
      ['新しいクリップ', '中間のクリップ', '古いクリップ'],
    );
  });

  test('updateでタイトル・コメント・本文を更新できる', () async {
    final repository = FirebaseClipRepository(FakeFirebaseFirestore());
    final created = await repository.create(
      ClipModel(
        id: '',
        pageId: 'page-test-1',
        title: '元のタイトル',
        content: '元の本文',
        createdAt: DateTime(2026, 1, 1),
        updatedAt: DateTime(2026, 1, 1),
      ),
    );

    await repository.update(
      created.copyWith(
        title: 'リネーム後',
        comment: '新しいコメント',
        content: '新しい本文',
        updatedAt: DateTime(2026, 1, 2),
      ),
    );

    final clips = await repository.fetchAllByPage('page-test-1');
    expect(clips.single.title, 'リネーム後');
    expect(clips.single.comment, '新しいコメント');
    expect(clips.single.content, '新しい本文');
    expect(clips.single.updatedAt, DateTime(2026, 1, 2));
  });

  test('deleteでClipが削除される', () async {
    final repository = FirebaseClipRepository(FakeFirebaseFirestore());
    final created = await repository.create(
      ClipModel(
        id: '',
        pageId: 'page-test-1',
        title: 'テストクリップ',
        content: 'content',
        createdAt: DateTime(2026, 1, 1),
        updatedAt: DateTime(2026, 1, 1),
      ),
    );

    await repository.delete(created.id);

    final clips = await repository.fetchAllByPage('page-test-1');
    expect(clips, isEmpty);
  });
}
