import 'package:flutter/material.dart';

import '../../models/clip_model.dart';
import '../../shared_widgets/app_icon_button.dart';

/// ClipCardの「・・・」メニューボタン。
///
/// 押すと「編集」「削除」のメニューを表示する。実際の反映処理
/// （編集画面を開く・削除する）は次フェーズで実装するため、
/// 現時点では選択結果を[debugPrint]で確認できるようにしている。
///
/// 使用例:
/// ```dart
/// ClipCardMenu(clip: clip)
/// ```
class ClipCardMenu extends StatelessWidget {
  const ClipCardMenu({super.key, required this.clip});

  final ClipModel clip;

  @override
  Widget build(BuildContext context) {
    return Builder(
      builder: (menuContext) => AppIconButton(
        icon: Icons.more_horiz,
        size: 16,
        tooltip: 'メニュー',
        onPressed: () => _showMenu(menuContext),
      ),
    );
  }

  Future<void> _showMenu(BuildContext context) async {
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

    if (selected == null) return;
    debugPrint('ClipCardMenu: "$selected" が選択されました (clipId: ${clip.id})');
  }
}
