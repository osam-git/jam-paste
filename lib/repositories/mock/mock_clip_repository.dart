import '../../models/clip_model.dart';
import '../interfaces/clip_repository.dart';

class MockClipRepository implements ClipRepository {
  final List<ClipModel> _clips = [
    ClipModel(
      id: 'clip-1',
      pageId: 'page-1',
      title: 'サンプルクリップ1',
      comment: '動作確認用のメモ',
      content: 'console.log("hello");',
      createdAt: DateTime(2026, 1, 1, 9),
      updatedAt: DateTime(2026, 1, 1, 9),
    ),
    ClipModel(
      id: 'clip-2',
      pageId: 'page-1',
      title: 'サンプルクリップ2',
      content: 'SELECT * FROM users;',
      createdAt: DateTime(2026, 1, 1, 10),
      updatedAt: DateTime(2026, 1, 1, 10),
    ),
    ClipModel(
      id: 'clip-3',
      pageId: 'page-2',
      title: 'サンプルクリップ3',
      comment: 'クイックメモ用のスニペット',
      content: 'import numpy as np',
      createdAt: DateTime(2026, 1, 2, 9),
      updatedAt: DateTime(2026, 1, 2, 9),
    ),
    ClipModel(
      id: 'clip-4',
      pageId: 'page-1',
      title: '長文サンプルクリップ',
      content: List.filled(
        5,
        'これはカードの高さ統一を確認するための長文サンプルです。\n'
            'ClipCardは本文の先頭数行のみをプレビュー表示し、それ以降は省略されます。\n'
            '何行にもわたる長いテキストであっても、カード自体の高さは短文クリップと\n'
            '完全に同じになる必要があります。\n'
            '以下はダミーの本文です。',
      ).join('\n'),
      createdAt: DateTime(2026, 1, 1, 11),
      updatedAt: DateTime(2026, 1, 1, 11),
    ),
  ];

  @override
  Future<List<ClipModel>> fetchAllByPage(String pageId) async {
    return _clips.where((c) => c.pageId == pageId).toList();
  }

  @override
  Future<ClipModel> create(ClipModel clip) async {
    _clips.add(clip);
    return clip;
  }

  @override
  Future<void> update(ClipModel clip) async {
    final index = _clips.indexWhere((c) => c.id == clip.id);
    if (index != -1) {
      _clips[index] = clip;
    }
  }

  @override
  Future<void> delete(String id) async {
    _clips.removeWhere((c) => c.id == id);
  }
}
