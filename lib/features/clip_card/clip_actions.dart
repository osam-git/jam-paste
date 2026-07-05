import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/clip_model.dart';
import '../../providers/repository_providers.dart';
import '../../shared_widgets/app_button.dart';
import '../../shared_widgets/app_dialog.dart';
import '../../shared_widgets/app_dialog_text_field.dart';
import '../../shared_widgets/app_toast.dart';
import 'clip_card_providers.dart';

/// Clipのタイトル・コメント・本文を更新し、一覧を再取得させる。
Future<void> updateClip(
  WidgetRef ref,
  ClipModel clip, {
  required String title,
  required String? comment,
  required String content,
}) async {
  await ref
      .read(clipRepositoryProvider)
      .update(
        clip.copyWith(
          title: title,
          comment: comment,
          content: content,
          updatedAt: DateTime.now(),
        ),
      );

  ref.invalidate(clipsByPageProvider(clip.pageId));
}

/// Clipを削除し、一覧を再取得させる。
Future<void> deleteClip(WidgetRef ref, ClipModel clip) async {
  await ref.read(clipRepositoryProvider).delete(clip.id);
  ref.invalidate(clipsByPageProvider(clip.pageId));
}

/// クリップの本文（content）のみを編集するダイアログを開き、
/// 保存内容をもとに[updateClip]を呼び出す。
///
/// タイトル・コメントはClipCard上での直接編集（クリックしての編集・
/// 入力停止後の自動保存）で完結するため、このダイアログでは扱わない。
Future<void> showEditClipContentDialog(
  BuildContext context,
  WidgetRef ref,
  ClipModel clip,
) async {
  var content = clip.content;

  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AppDialog(
      title: '本文を編集',
      content: AppDialogTextField(
        initialValue: clip.content,
        autofocus: true,
        hintText: '本文',
        maxLines: 10,
        onChanged: (value) => content = value,
      ),
      actions: [
        AppTextButton(
          label: 'キャンセル',
          onPressed: () => Navigator.of(dialogContext).pop(false),
        ),
        AppPrimaryButton(
          label: '保存する',
          onPressed: () => Navigator.of(dialogContext).pop(true),
        ),
      ],
    ),
  );

  if (confirmed != true) return;

  await updateClip(
    ref,
    clip,
    title: clip.title,
    comment: clip.comment,
    content: content,
  );
}

/// ・・・メニューで「削除」が選択された時点で、確認ダイアログを挟まず
/// 即座に[deleteClip]を呼び出す。
///
/// クリップは他のモデル（フォルダ・ページ）と異なりカスケード削除の
/// 影響範囲が無く、誤操作の被害も小さいため、確認ダイアログは意図的に
/// 廃止している。削除したことだけをToastで簡潔にフィードバックする
/// （誤操作からの復元機能は持たせない）。
Future<void> deleteClipAndNotify(
  BuildContext context,
  WidgetRef ref,
  ClipModel clip,
) async {
  await deleteClip(ref, clip);
  if (!context.mounted) return;
  showAppToast(context, '削除しました');
}
