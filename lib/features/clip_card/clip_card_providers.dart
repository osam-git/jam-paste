import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/clip_model.dart';
import '../../providers/repository_providers.dart';

/// 指定したPage配下のClip一覧を取得する。
final clipsByPageProvider = FutureProvider.family<List<ClipModel>, String>((
  ref,
  pageId,
) {
  return ref.watch(clipRepositoryProvider).fetchAllByPage(pageId);
});
