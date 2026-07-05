import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/clip_model.dart';
import '../../shared_widgets/app_icon_button.dart';
import 'clip_actions.dart';

/// ClipCardの「・・・」メニューボタン。
///
/// 押すと「編集」「削除」のメニューを表示する。「編集」は本文のみを
/// 編集するダイアログを開き[updateClip]を（タイトル・コメントはClipCard
/// 上での直接編集で完結するため対象外）呼び出し、「削除」は確認ダイアログ
/// を挟まず即座に[deleteClip]を呼び出す（誤操作の影響が小さいため）。
///
/// 使用例:
/// ```dart
/// ClipCardMenu(clip: clip)
/// ```
class ClipCardMenu extends ConsumerWidget {
  const ClipCardMenu({super.key, required this.clip});

  final ClipModel clip;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Builder(
      builder: (menuContext) => AppIconButton(
        icon: Icons.more_horiz,
        size: 16,
        tooltip: 'メニュー',
        onPressed: () => _showMenu(menuContext, ref),
      ),
    );
  }

  Future<void> _showMenu(BuildContext context, WidgetRef ref) async {
    final renderBox = context.findRenderObject() as RenderBox;
    final overlay =
        Overlay.of(context).context.findRenderObject() as RenderBox;
    final position = RelativeRect.fromRect(
      Rect.fromPoints(
        renderBox.localToGlobal(Offset.zero, ancestor: overlay),
        renderBox.localToGlobal(
          renderBox.size.bottomRight(Offset.zero),
          ancestor: overlay,
        ),
      ),
      Offset.zero & overlay.size,
    );

    final selected = await showMenu<String>(
      context: context,
      position: position,
      items: const [
        PopupMenuItem(value: 'edit', child: Text('編集')),
        PopupMenuItem(value: 'delete', child: Text('削除')),
      ],
    );

    if (selected == null || !context.mounted) return;
    if (selected == 'edit') {
      await showEditClipContentDialog(context, ref, clip);
    } else {
      await deleteClipAndNotify(context, ref, clip);
    }
  }
}
