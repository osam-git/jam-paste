import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/folder.dart';
import '../../providers/repository_providers.dart';
import '../sidebar/sidebar_providers.dart';

const _shareIdChars =
    'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';
const _shareIdLength = 8;

String _generateShareId() {
  final random = Random.secure();
  return String.fromCharCodes(
    Iterable.generate(
      _shareIdLength,
      (_) => _shareIdChars.codeUnitAt(random.nextInt(_shareIdChars.length)),
    ),
  );
}

/// 対象Folderの共有リンクを取得する。
///
/// 既にshareIdが発行済みの場合は新規生成せずそれをそのまま使う。未発行の
/// 場合のみランダムな英数字8文字のIDを生成し、FolderRepository経由で
/// そのFolderのshareIdフィールドに保存する。
///
/// リンクは現在アプリが動作しているホスト（[Uri.base]）を基準に組み立てる
/// ため、ホスト名をハードコードしない。
Future<String> getOrCreateShareLink(WidgetRef ref, Folder folder) async {
  var shareId = folder.shareId;

  if (shareId == null || shareId.isEmpty) {
    shareId = _generateShareId();
    await ref
        .read(folderRepositoryProvider)
        .update(folder.copyWith(shareId: shareId));
    ref.invalidate(foldersProvider);
  }

  return '${Uri.base.origin}/share/$shareId';
}
