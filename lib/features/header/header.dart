import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_spacing.dart';
import 'header_providers.dart';

/// メインコンテンツ最上部に表示する、パンくずのみのシンプルなHeader。
///
/// 「ワークスペース名 > ページ名」の形式で選択中Pageの位置を表示する。
/// 未選択時は「ページを選択してください」のプレースホルダーを表示する。
///
/// 要件定義により、新規ページ作成ボタン等は本Widgetには一切設置しない。
///
/// 使用例:
/// ```dart
/// const Header()
/// ```
class Header extends ConsumerWidget {
  const Header({super.key});

  /// Headerの高さ。
  static const double height = 60;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final breadcrumbAsync = ref.watch(selectedWorkspacePageProvider);

    return Container(
      height: height,
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(
          bottom: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
      ),
      child: breadcrumbAsync.when(
        data: (workspacePage) {
          if (workspacePage == null) {
            return _PlaceholderText(theme: theme);
          }
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                workspacePage.workspace.name,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xs,
                ),
                child: Icon(
                  Icons.chevron_right,
                  size: 16,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              Text(
                workspacePage.page.title,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          );
        },
        loading: () => const SizedBox(
          width: 16,
          height: 16,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
        error: (error, stackTrace) => Text(
          '読み込みに失敗しました',
          style: theme.textTheme.bodyMedium,
        ),
      ),
    );
  }
}

class _PlaceholderText extends StatelessWidget {
  const _PlaceholderText({required this.theme});

  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Text(
      'ページを選択してください',
      style: theme.textTheme.bodyMedium?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}
