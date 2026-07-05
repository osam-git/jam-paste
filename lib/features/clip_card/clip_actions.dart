import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_spacing.dart';
import '../../models/clip_model.dart';
import '../../providers/repository_providers.dart';
import '../../shared_widgets/app_button.dart';
import '../../shared_widgets/app_confirm_dialog.dart';
import '../../shared_widgets/app_dialog.dart';
import '../../shared_widgets/app_dialog_text_field.dart';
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

/// クリップ編集ダイアログ（タイトル・コメント・本文）を開き、
/// 保存内容をもとに[updateClip]を呼び出す。
Future<void> showEditClipDialog(
  BuildContext context,
  WidgetRef ref,
  ClipModel clip,
) async {
  var title = clip.title;
  var comment = clip.comment ?? '';
  var content = clip.content;

  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AppDialog(
      title: 'クリップを編集',
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppDialogTextField(
            initialValue: clip.title,
            autofocus: true,
            hintText: 'タイトル',
            onChanged: (value) => title = value,
          ),
          const SizedBox(height: AppSpacing.sm),
          AppDialogTextField(
            initialValue: clip.comment ?? '',
            hintText: 'コメント（任意）',
            onChanged: (value) => comment = value,
          ),
          const SizedBox(height: AppSpacing.sm),
          AppDialogTextField(
            initialValue: clip.content,
            hintText: '本文',
            maxLines: 6,
            onChanged: (value) => content = value,
          ),
        ],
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

  title = title.trim();
  comment = comment.trim();

  if (confirmed != true) return;

  await updateClip(
    ref,
    clip,
    title: title,
    comment: comment.isEmpty ? null : comment,
    content: content,
  );
}

/// クリップ削除の確認ダイアログを開き、確定した場合のみ[deleteClip]を呼び出す。
Future<void> showDeleteClipDialog(
  BuildContext context,
  WidgetRef ref,
  ClipModel clip,
) async {
  final confirmed = await showAppConfirmDialog(
    context,
    targetName: clip.title.isEmpty ? '無題のメモ' : clip.title,
  );
  if (!confirmed) return;
  await deleteClip(ref, clip);
}
