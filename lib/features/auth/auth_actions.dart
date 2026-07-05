import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared_widgets/app_confirm_dialog.dart';
import '../../shared_widgets/app_toast.dart';
import 'auth_state_provider.dart';

/// Googleアカウント連携を実行し、結果をToastで通知する。
///
/// 共有ボタン押下時・アカウント連携バナーからのリンク押下時など、
/// 「連携する」を選んだ後に共通で呼び出す処理。
Future<void> linkWithGoogleAndNotify(BuildContext context, WidgetRef ref) async {
  try {
    await ref.read(authRepositoryProvider).linkWithGoogle();
    if (!context.mounted) return;
    showAppToast(context, '連携が完了しました（共有リンクの発行機能は近日実装予定です）');
  } on FirebaseAuthException catch (e) {
    if (!context.mounted) return;
    showAppToast(context, e.message ?? '連携に失敗しました');
  } catch (_) {
    if (!context.mounted) return;
    showAppToast(context, '連携に失敗しました');
  }
}

/// Googleアカウント連携の確認ダイアログを表示し、「連携する」が選ばれた
/// 場合のみ[linkWithGoogleAndNotify]を実行する。
///
/// フォルダの「共有」ボタン押下時、匿名ユーザーである場合に使用する。
Future<void> showLinkGoogleAccountConfirmDialog(
  BuildContext context,
  WidgetRef ref,
) async {
  final confirmed = await showAppConfirmDialog(
    context,
    title: 'Googleアカウントと連携しますか？',
    targetName: '共有するにはGoogleアカウントとの連携が必要です。',
    confirmLabel: '連携する',
  );
  if (!confirmed || !context.mounted) return;
  await linkWithGoogleAndNotify(context, ref);
}
