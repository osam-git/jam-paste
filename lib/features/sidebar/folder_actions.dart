import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/id_generator.dart';
import '../../models/folder.dart';
import '../../providers/repository_providers.dart';
import '../../providers/ui_state_providers.dart';
import '../../shared_widgets/app_button.dart';
import '../../shared_widgets/app_confirm_dialog.dart';
import '../../shared_widgets/app_dialog.dart';
import '../../shared_widgets/app_dialog_text_field.dart';
import '../header/header_providers.dart';
import 'sidebar_providers.dart';

/// 新規Folderを作成し、一覧系Providerを再取得させる。
///
/// 認証がまだ完了していない（ownerIdがnull）場合は何もしない。
Future<void> createFolder(WidgetRef ref, {required String name}) async {
  final ownerId = ref.read(currentUserIdProvider);
  if (ownerId == null) return;

  await ref
      .read(folderRepositoryProvider)
      .create(
        Folder(
          id: generateId('folder'),
          ownerId: ownerId,
          name: name,
          createdAt: DateTime.now(),
        ),
      );

  ref.invalidate(foldersProvider);
  ref.invalidate(allFolderPagesProvider);
}

/// Folder名を更新し、一覧系Providerを再取得させる。
Future<void> updateFolderName(
  WidgetRef ref,
  Folder folder,
  String name,
) async {
  await ref.read(folderRepositoryProvider).update(folder.copyWith(name: name));

  ref.invalidate(foldersProvider);
  ref.invalidate(allFolderPagesProvider);
}

/// Folderと、配下の全Page・全Clipをカスケードで削除する。
///
/// 削除対象のPageの中に現在選択中のPageが含まれていた場合は、
/// [selectedPageIdProvider] をnullにリセットする。
Future<void> deleteFolderCascade(WidgetRef ref, Folder folder) async {
  final pageRepository = ref.read(pageRepositoryProvider);
  final clipRepository = ref.read(clipRepositoryProvider);

  final pages = await pageRepository.fetchAllByFolder(folder.id);
  for (final page in pages) {
    final clips = await clipRepository.fetchAllByPage(page.id);
    for (final clip in clips) {
      await clipRepository.delete(clip.id);
    }
    await pageRepository.delete(page.id);
  }
  await ref.read(folderRepositoryProvider).delete(folder.id);

  final selectedPageId = ref.read(selectedPageIdProvider);
  if (selectedPageId != null && pages.any((p) => p.id == selectedPageId)) {
    ref.read(selectedPageIdProvider.notifier).state = null;
  }

  ref.invalidate(foldersProvider);
  ref.invalidate(allFolderPagesProvider);
}

/// フォルダ作成ダイアログを開き、入力内容をもとに[createFolder]を呼び出す。
Future<void> showCreateFolderDialog(BuildContext context, WidgetRef ref) async {
  var name = '';

  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AppDialog(
      title: 'フォルダ作成',
      content: AppDialogTextField(
        autofocus: true,
        hintText: 'フォルダ名を入力',
        onChanged: (value) => name = value,
      ),
      actions: [
        AppTextButton(
          label: 'キャンセル',
          onPressed: () => Navigator.of(dialogContext).pop(false),
        ),
        AppPrimaryButton(
          label: '作成する',
          onPressed: () => Navigator.of(dialogContext).pop(true),
        ),
      ],
    ),
  );

  final trimmedName = name.trim();
  if (confirmed != true || trimmedName.isEmpty) return;
  await createFolder(ref, name: trimmedName);
}

/// フォルダ編集ダイアログを開き、入力内容をもとに[updateFolderName]を呼び出す。
Future<void> showEditFolderDialog(
  BuildContext context,
  WidgetRef ref,
  Folder folder,
) async {
  var name = folder.name;

  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AppDialog(
      title: 'フォルダ名を編集',
      content: AppDialogTextField(
        initialValue: folder.name,
        autofocus: true,
        hintText: 'フォルダ名を入力',
        onChanged: (value) => name = value,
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

  final trimmedName = name.trim();
  if (confirmed != true || trimmedName.isEmpty) return;
  await updateFolderName(ref, folder, trimmedName);
}

/// フォルダ削除の確認ダイアログを開き、確定した場合のみ
/// [deleteFolderCascade] を呼び出す。
Future<void> showDeleteFolderDialog(
  BuildContext context,
  WidgetRef ref,
  Folder folder,
) async {
  final confirmed = await showAppConfirmDialog(
    context,
    targetName: folder.name,
    description: 'フォルダを削除すると、配下のページとクリップもすべて削除されます。この操作は取り消せません。',
  );
  if (!confirmed) return;
  await deleteFolderCascade(ref, folder);
}
