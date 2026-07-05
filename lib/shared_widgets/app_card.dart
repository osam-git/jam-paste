import 'package:flutter/material.dart';

import '../core/constants/app_spacing.dart';

/// 白背景・角丸・薄いボーダー（または軽い影）を持つ汎用カードコンテナ。
///
/// Sidebarのフォルダブロックや ClipCard など、カードの高さを統一したい
/// 複数箇所で使い回すことを想定している。[height] を指定すると高さが
/// 固定され、null なら子の内容に応じて可変になる。
///
/// 使用例:
/// ```dart
/// AppCard(
///   height: 96,
///   onTap: () {},
///   child: const Text('クリップのタイトル'),
/// )
/// ```
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.height,
    this.padding = const EdgeInsets.all(AppSpacing.md),
    this.onTap,
    this.borderRadius = const BorderRadius.all(Radius.circular(AppRadius.md)),
  });

  final Widget child;

  /// カードの高さ。null の場合は子の内容に応じた可変の高さになる。
  final double? height;

  final EdgeInsetsGeometry padding;

  /// カード全体をタップ可能にする場合に指定する。
  final VoidCallback? onTap;

  /// カードの角丸。角丸なしにしたい場合は[BorderRadius.zero]を指定する
  /// （例: ClipCardは角丸なしの直角カードにする）。
  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    final card = Ink(
      height: height,
      padding: onTap == null ? padding : null,
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: borderRadius,
        border: Border.all(color: colorScheme.outlineVariant),
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: onTap == null
          ? child
          : Padding(padding: padding, child: child),
    );

    if (onTap == null) {
      return card;
    }

    return Material(
      color: Colors.transparent,
      borderRadius: borderRadius,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: card,
      ),
    );
  }
}
