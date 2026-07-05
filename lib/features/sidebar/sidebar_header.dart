import 'package:flutter/material.dart';

import '../../core/constants/app_spacing.dart';

/// Sidebar最上部に表示する、アプリロゴ＋アプリ名の部分。
///
/// 使用例:
/// ```dart
/// const SidebarHeader()
/// ```
class SidebarHeader extends StatelessWidget {
  const SidebarHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.md,
      ),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: colorScheme.primary,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Icon(
              Icons.content_paste_rounded,
              size: 16,
              color: colorScheme.onPrimary,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Text(
            'Jam Paste',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
