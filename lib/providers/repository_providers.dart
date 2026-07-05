import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../repositories/firebase/firebase_clip_repository.dart';
import '../repositories/firebase/firebase_folder_repository.dart';
import '../repositories/firebase/firebase_page_repository.dart';
import '../repositories/interfaces/clip_repository.dart';
import '../repositories/interfaces/folder_repository.dart';
import '../repositories/interfaces/page_repository.dart';

// Firebase実装を返す。Mock実装（repositories/mock/）はウィジェットテストや
// ローカル開発用プレビューページ（/dev/以下）で引き続き使う可能性があるため
// 削除せず残してある。差し替えが必要な場合はここだけを変更すればよい。
final folderRepositoryProvider = Provider<FolderRepository>((ref) {
  return FirebaseFolderRepository(FirebaseFirestore.instance);
});

final pageRepositoryProvider = Provider<PageRepository>((ref) {
  return FirebasePageRepository(FirebaseFirestore.instance);
});

final clipRepositoryProvider = Provider<ClipRepository>((ref) {
  return FirebaseClipRepository(FirebaseFirestore.instance);
});
