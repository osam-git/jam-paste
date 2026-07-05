import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/id_generator.dart';
import '../../models/page_model.dart';
import '../../providers/repository_providers.dart';
import '../../providers/ui_state_providers.dart';
import '../../shared_widgets/app_button.dart';
import '../../shared_widgets/app_confirm_dialog.dart';
import '../../shared_widgets/app_dialog.dart';
import '../../shared_widgets/app_dialog_text_field.dart';
import '../header/header_providers.dart';
import 'sidebar_providers.dart';

/// 指定したFolder配下に新規Pageを作成し、一覧系Providerを再取得させる。
Future<void> createPage(
  WidgetRef ref, {
  required String folderId,
  required String title,
}) async {
  final pageRepository = ref.read(pageRepositoryProvider);
  final existing = await pageRepository.fetchAllByFolder(folderId);
  final nextOrder = existing.isEmpty
      ? 0
      : existing.map((p) => p.order).reduce((a, b) => a > b ? a : b) + 1;

  await pageRepository.create(
    PageModel(
      id: generateId('page'),
      folderId: folderId,
      title: title,
      order: nextOrder,
      createdAt: DateTime.now(),
    ),
  );

  ref.invalidate(pagesByFolderProvider(folderId));
  ref.invalidate(allFolderPagesProvider);
}

/// Pageのタイトルを更新し、一覧系Providerを再取得させる。
Future<void> updatePageTitle(
  WidgetRef ref,
  PageModel page,
  String title,
) async {
  await ref.read(pageRepositoryProvider).update(page.copyWith(title: title));

  ref.invalidate(pagesByFolderProvider(page.folderId));
  ref.invalidate(allFolderPagesProvider);
}

/// Pageと、配下の全Clipをカスケードで削除する。
///
/// 削除対象が現在選択中のPageだった場合は、[selectedPageIdProvider] を
/// nullにリセットする。
Future<void> deletePageCascade(WidgetRef ref, PageModel page) async {
  final clipRepository = ref.read(clipRepositoryProvider);

  final clips = await clipRepository.fetchAllByPage(page.id);
  for (final clip in clips) {
    await clipRepository.delete(clip.id);
  }
  await ref.read(pageRepositoryProvider).delete(page.id);

  if (ref.read(selectedPageIdProvider) == page.id) {
    ref.read(selectedPageIdProvider.notifier).state = null;
  }

  ref.invalidate(pagesByFolderProvider(page.folderId));
  ref.invalidate(allFolderPagesProvider);
}

/// ページ作成ダイアログを開き、入力内容をもとに[createPage]を呼び出す。
Future<void> showCreatePageDialog(
  BuildContext context,
  WidgetRef ref,
  String folderId,
) async {
  var title = '';

  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AppDialog(
      title: 'ページ作成',
      content: AppDialogTextField(
        autofocus: true,
        hintText: 'ページ名を入力',
        onChanged: (value) => title = value,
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

  final trimmedTitle = title.trim();
  if (confirmed != true || trimmedTitle.isEmpty) return;
  await createPage(ref, folderId: folderId, title: trimmedTitle);
}

/// ページ編集ダイアログを開き、入力内容をもとに[updatePageTitle]を呼び出す。
Future<void> showEditPageDialog(
  BuildContext context,
  WidgetRef ref,
  PageModel page,
) async {
  var title = page.title;

  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AppDialog(
      title: 'ページ名を編集',
      content: AppDialogTextField(
        initialValue: page.title,
        autofocus: true,
        hintText: 'ページ名を入力',
        onChanged: (value) => title = value,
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

  final trimmedTitle = title.trim();
  if (confirmed != true || trimmedTitle.isEmpty) return;
  await updatePageTitle(ref, page, trimmedTitle);
}

/// ページ削除の確認ダイアログを開き、確定した場合のみ
/// [deletePageCascade] を呼び出す。
Future<void> showDeletePageDialog(
  BuildContext context,
  WidgetRef ref,
  PageModel page,
) async {
  final confirmed = await showAppConfirmDialog(
    context,
    targetName: page.title,
    description: 'ページを削除すると、配下のクリップもすべて削除されます。この操作は取り消せません。',
  );
  if (!confirmed) return;
  await deletePageCascade(ref, page);
}
