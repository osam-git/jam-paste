import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/constants/app_spacing.dart';
import '../../shared_widgets/app_confirm_dialog.dart';
import '../../shared_widgets/app_icon_button.dart';
import '../auth/account_link_banner.dart';
import '../auth/auth_repository.dart';
import '../auth/auth_state_provider.dart';

const String _termsOfServiceUrl =
    'https://leeward-radius-06e.notion.site/394e0cdb0d8f801a8609e67994e5f146?pvs=74';
const String _privacyPolicyUrl =
    'https://leeward-radius-06e.notion.site/394e0cdb0d8f80c4b08fe1bea51daeb1?pvs=74';

/// Sidebar最下部に表示する、現在のユーザー情報＋ログアウトボタン。
///
/// 匿名ユーザーの場合は「ゲスト」と表示し、その直上に
/// [AccountLinkBanner]（Googleアカウント連携の案内）を表示する。
/// Google連携済みの場合は表示名またはメールアドレスを表示する。
///
/// 匿名ユーザーがサインアウトすると、次回起動時には全く別の匿名アカウント
/// になり今のデータに二度とアクセスできなくなる（誤操作による事実上の
/// データ消失につながる）ため、匿名ユーザーにはサインアウトボタンを
/// そもそも表示しない。Google連携済みユーザーにのみ表示する。
///
/// 最下部には「利用規約」「プライバシーポリシー」へのリンクを常時表示する。
///
/// 使用例:
/// ```dart
/// const SidebarUserFooter()
/// ```
class SidebarUserFooter extends ConsumerWidget {
  const SidebarUserFooter({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateChangesProvider).value;
    if (user == null) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final isAnonymous = AuthRepository.isAnonymous(user);
    final label = isAnonymous
        ? 'ゲスト'
        : (user.displayName ?? user.email ?? 'アカウント');

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const AccountLinkBanner(),
        Container(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.sm,
            AppSpacing.sm,
            AppSpacing.md,
          ),
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(color: theme.colorScheme.outlineVariant),
            ),
          ),
          child: Row(
            children: [
              Icon(
                isAnonymous ? Icons.person_outline : Icons.person,
                size: 20,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall,
                ),
              ),
              // 匿名ユーザーは誤ってサインアウトすると今のデータに
              // 二度とアクセスできなくなるため、ボタン自体を表示しない。
              if (!isAnonymous)
                AppIconButton(
                  icon: Icons.logout,
                  size: 16,
                  tooltip: 'ログアウト',
                  onPressed: () => _handleSignOut(context, ref),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            0,
            AppSpacing.md,
            AppSpacing.sm,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const _FooterLink(label: '利用規約', url: _termsOfServiceUrl),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xs,
                ),
                child: Text(
                  '・',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              const _FooterLink(label: 'プライバシーポリシー', url: _privacyPolicyUrl),
            ],
          ),
        ),
      ],
    );
  }

  // ログアウトボタンはGoogle連携済みユーザーにのみ表示されるため、
  // ここに到達するのは連携済みユーザーの場合のみ。
  Future<void> _handleSignOut(BuildContext context, WidgetRef ref) async {
    final confirmed = await showAppConfirmDialog(
      context,
      title: 'ログアウトしますか？',
      targetName: 'このアカウントからログアウトします。',
      confirmLabel: 'ログアウト',
    );
    if (!confirmed) return;
    await ref.read(authRepositoryProvider).signOut();
  }
}

/// Sidebar最下部の「利用規約」「プライバシーポリシー」用の、控えめな
/// テキストリンク。タップすると新しいタブでURLを開く。
class _FooterLink extends StatelessWidget {
  const _FooterLink({required this.label, required this.url});

  final String label;
  final String url;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () =>
          launchUrl(Uri.parse(url), webOnlyWindowName: '_blank'),
      child: Text(
        label,
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
