import 'package:flutter_test/flutter_test.dart';
import 'package:jam_paste/models/clip_model.dart';
import 'package:jam_paste/repositories/mock/mock_clip_repository.dart';

void main() {
  test('追加したClipが取得でき、削除後は取得できなくなる', () async {
    final repository = MockClipRepository();
    const pageId = 'page-test-1';

    final created = await repository.create(
      ClipModel(
        id: 'clip-test-1',
        pageId: pageId,
        title: 'テストクリップ',
        content: 'print("hello")',
        createdAt: DateTime(2026, 1, 1),
        updatedAt: DateTime(2026, 1, 1),
      ),
    );

    var clips = await repository.fetchAllByPage(pageId);
    expect(clips, contains(created));

    await repository.delete(created.id);

    clips = await repository.fetchAllByPage(pageId);
    expect(clips, isNot(contains(created)));
  });
}
