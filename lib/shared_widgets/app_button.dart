import 'package:flutter/material.dart';

import '../core/constants/app_spacing.dart';

/// アクセントカラー（紫背景・白文字）のボタン。
///
/// 使用例:
/// ```dart
/// AppPrimaryButton(
///   label: '保存する',
///   icon: Icons.check,
///   onPressed: () {},
/// )
/// ```
class AppPrimaryButton extends StatelessWidget {
  const AppPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;

  /// ボタン左側に表示するアイコン（省略可）。
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    final style = ElevatedButton.styleFrom(
      backgroundColor: colorScheme.primary,
      foregroundColor: colorScheme.onPrimary,
      disabledBackgroundColor: colorScheme.primary.withValues(alpha: 0.4),
      disabledForegroundColor: colorScheme.onPrimary.withValues(alpha: 0.8),
      elevation: 0,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
    );

    if (icon == null) {
      return ElevatedButton(
        onPressed: onPressed,
        style: style,
        child: Text(label),
      );
    }

    return ElevatedButton.icon(
      onPressed: onPressed,
      style: style,
      icon: Icon(icon, size: 18),
      label: Text(label),
    );
  }
}

/// 背景なし・紫文字のテキストボタン。ホバー時に薄い紫背景がつく。
///
/// 使用例:
/// ```dart
/// AppTextButton(
///   label: 'キャンセル',
///   onPressed: () => Navigator.of(context).pop(),
/// )
/// ```
class AppTextButton extends StatelessWidget {
  const AppTextButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;

  /// ボタン左側に表示するアイコン（省略可）。
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    final style = TextButton.styleFrom(
      foregroundColor: colorScheme.primary,
      // overlayColor（ホバー・押下時の色）は指定せず、Theme側の
      // hoverColor/splashColor（灰色に統一）に委ねる。
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
    );

    if (icon == null) {
      return TextButton(
        onPressed: onPressed,
        style: style,
        child: Text(label),
      );
    }

    return TextButton.icon(
      onPressed: onPressed,
      style: style,
      icon: Icon(icon, size: 18),
      label: Text(label),
    );
  }
}
