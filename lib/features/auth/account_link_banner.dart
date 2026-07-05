import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_spacing.dart';
import '../sidebar/sidebar_providers.dart';
import 'auth_actions.dart';
import 'auth_repository.dart';
import 'auth_state_provider.dart';

/// 匿名ユーザー向けの、Googleアカウント連携を促すリマインダーバナー。
///
/// 現在のユーザーが匿名で、かつ自分がownerIdとして1件以上のFolderを
/// 持っている場合にのみ表示する。閉じるボタンで一時的に非表示にできるが、
/// それはこのセッション（アプリを開いている間）限定で、次回起動時には
/// 条件を満たせば再度表示される。
///
/// Sidebar下部、[SidebarUserFooter] のユーザー情報エリアの直上に配置する。
///
/// 使用例:
/// ```dart
/// const AccountLinkBanner()
/// ```
class AccountLinkBanner extends ConsumerStatefulWidget {
  const AccountLinkBanner({super.key});

  @override
  ConsumerState<AccountLinkBanner> createState() => _AccountLinkBannerState();
}

class _AccountLinkBannerState extends ConsumerState<AccountLinkBanner> {
  bool _dismissed = false;

  @override
  Widget build(BuildContext context) {
    if (_dismissed) return const SizedBox.shrink();

    final user = ref.watch(authStateChangesProvider).value;
    if (!AuthRepository.isAnonymous(user)) return const SizedBox.shrink();

    final folders = ref.watch(foldersProvider).value;
    if (folders == null || folders.isEmpty) return const SizedBox.shrink();

    final theme = Theme.of(context);

    return Container(
      margin: const EdgeInsets.fromLTRB(
        AppSpacing.sm,
        AppSpacing.xs,
        AppSpacing.sm,
        AppSpacing.md,
      ),
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'ゲストとして利用中です',
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'ブラウザのデータを消去したり、別のブラウザ・端末で開いたりすると、'
                  'このデータには二度とアクセスできなくなります。',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                OutlinedButton(
                  onPressed: () => linkWithGoogleAndNotify(context, ref),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: theme.colorScheme.primary,
                    side: BorderSide(color: theme.colorScheme.primary),
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.zero,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.xs,
                    ),
                  ),
                  child: Text(
                    'Googleアカウントと連携する',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => setState(() => _dismissed = true),
            child: Icon(
              Icons.close,
              size: 16,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
