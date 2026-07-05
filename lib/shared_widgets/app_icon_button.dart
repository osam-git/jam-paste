import 'package:flutter/material.dart';

/// ホバー時に薄い背景色がつく丸型のアイコンボタン。
///
/// ＋ボタン、・・・（メニュー）ボタン、共有ボタンなどで使用する想定。
///
/// 使用例:
/// ```dart
/// AppIconButton(
///   icon: Icons.add,
///   tooltip: '新規作成',
///   onPressed: () {},
/// )
/// ```
class AppIconButton extends StatelessWidget {
  const AppIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.size = 20,
    this.tooltip,
  });

  final IconData icon;
  final VoidCallback? onPressed;

  /// アイコン自体のサイズ。タップ範囲はこれより一回り大きくなる。
  final double size;

  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final diameter = size + 20;

    final button = Material(
      color: Colors.transparent,
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        hoverColor: colorScheme.primary.withValues(alpha: 0.1),
        splashColor: colorScheme.primary.withValues(alpha: 0.15),
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: diameter,
          height: diameter,
          child: Icon(icon, size: size, color: colorScheme.onSurfaceVariant),
        ),
      ),
    );

    if (tooltip == null) {
      return button;
    }

    return Tooltip(message: tooltip!, child: button);
  }
}
