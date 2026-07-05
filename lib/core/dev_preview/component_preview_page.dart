import 'package:flutter/material.dart';

import '../../shared_widgets/app_button.dart';
import '../../shared_widgets/app_card.dart';
import '../../shared_widgets/app_dialog.dart';
import '../../shared_widgets/app_icon_button.dart';
import '../../shared_widgets/app_toast.dart';
import '../constants/app_spacing.dart';

// 開発用の確認ページ。lib/shared_widgets の共通部品を一覧表示するための
// ものであり、本番リリース前にこのファイルと "/dev/components" ルートは
// 削除すること。
class ComponentPreviewPage extends StatelessWidget {
  const ComponentPreviewPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('共通部品プレビュー（開発用）')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Section(
              title: 'AppButton',
              child: Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  AppPrimaryButton(label: '保存する', onPressed: () {}),
                  AppPrimaryButton(
                    label: '新規作成',
                    icon: Icons.add,
                    onPressed: () {},
                  ),
                  const AppPrimaryButton(label: '無効化', onPressed: null),
                  AppTextButton(label: 'キャンセル', onPressed: () {}),
                  AppTextButton(
                    label: '削除',
                    icon: Icons.delete_outline,
                    onPressed: () {},
                  ),
                ],
              ),
            ),
            _Section(
              title: 'AppIconButton',
              child: Row(
                children: [
                  AppIconButton(
                    icon: Icons.add,
                    tooltip: '新規作成',
                    onPressed: () {},
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  AppIconButton(
                    icon: Icons.more_horiz,
                    tooltip: 'メニュー',
                    onPressed: () {},
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  AppIconButton(
                    icon: Icons.ios_share,
                    tooltip: '共有',
                    onPressed: () {},
                  ),
                ],
              ),
            ),
            _Section(
              title: 'AppCard',
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: AppCard(
                      onTap: () {},
                      child: const Text('可変の高さのカード（タップ可能）'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: AppCard(
                      height: 96,
                      child: const Text('高さを固定したカード（96px）'),
                    ),
                  ),
                ],
              ),
            ),
            _Section(
              title: 'AppToast',
              child: AppPrimaryButton(
                label: 'コピーしましたを表示',
                icon: Icons.copy,
                onPressed: () => showAppToast(context, 'コピーしました'),
              ),
            ),
            _Section(
              title: 'AppDialog',
              child: AppPrimaryButton(
                label: 'ダイアログを開く',
                onPressed: () => showDialog<void>(
                  context: context,
                  builder: (context) => AppDialog(
                    title: 'フォルダ作成',
                    content: const Text('ここに本文（TextFieldなど）を配置できます。'),
                    actions: [
                      AppTextButton(
                        label: 'キャンセル',
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                      AppPrimaryButton(
                        label: '作成する',
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: AppSpacing.md),
          child,
        ],
      ),
    );
  }
}
