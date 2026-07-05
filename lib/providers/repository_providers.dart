import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../repositories/interfaces/clip_repository.dart';
import '../repositories/interfaces/page_repository.dart';
import '../repositories/interfaces/workspace_repository.dart';
import '../repositories/mock/mock_clip_repository.dart';
import '../repositories/mock/mock_page_repository.dart';
import '../repositories/mock/mock_workspace_repository.dart';

// 現時点ではMock実装を返す。Firebase実装に差し替える際はここだけを変更する。
final workspaceRepositoryProvider = Provider<WorkspaceRepository>((ref) {
  return MockWorkspaceRepository();
});

final pageRepositoryProvider = Provider<PageRepository>((ref) {
  return MockPageRepository();
});

final clipRepositoryProvider = Provider<ClipRepository>((ref) {
  return MockClipRepository();
});
