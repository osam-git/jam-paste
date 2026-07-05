import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_spacing.dart';
import '../../models/folder.dart';
import '../../shared_widgets/app_button.dart';
import '../../shared_widgets/app_dialog.dart';
import '../../shared_widgets/app_icon_button.dart';
import '../../shared_widgets/app_toast.dart';
import 'share_link_service.dart';

/// フォルダの共有リンクを発行し、表示・コピーできるダイアログを開く。
///
/// shareIdが未発行の場合は[getOrCreateShareLink]がここで新規生成する。
Future<void> showShareLinkDialog(
  BuildContext context,
  WidgetRef ref,
  Folder folder,
) async {
  String link;
  try {
    link = await getOrCreateShareLink(ref, folder);
  } catch (_) {
    if (!context.mounted) return;
    showAppToast(context, '共有リンクの発行に失敗しました');
    return;
  }

  if (!context.mounted) return;

  await showDialog<void>(
    context: context,
    builder: (dialogContext) => AppDialog(
      title: '共有リンク',
      content: _ShareLinkContent(link: link),
      actions: [
        AppTextButton(
          label: '閉じる',
          onPressed: () => Navigator.of(dialogContext).pop(),
        ),
      ],
    ),
  );
}

class _ShareLinkContent extends StatelessWidget {
  const _ShareLinkContent({required this.link});

  final String link;

  Future<void> _handleCopy(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: link));
    if (!context.mounted) return;
    showAppToast(context, 'リンクをコピーしました');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: SelectableText(link, style: theme.textTheme.bodyMedium),
            ),
            AppIconButton(
              icon: Icons.copy_outlined,
              tooltip: 'コピー',
              onPressed: () => _handleCopy(context),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          'このリンクを知っている人は誰でも編集できます。',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
