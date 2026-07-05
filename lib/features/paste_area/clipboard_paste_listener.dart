import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/id_generator.dart';
import '../../models/clip_model.dart';
import '../../providers/repository_providers.dart';
import '../../providers/ui_state_providers.dart';
import '../../shared_widgets/app_toast.dart';
import '../clip_card/clip_card_providers.dart';

/// Command+V（Mac）/ Ctrl+V（Windows・Linux）でクリップボードの内容から
/// 新規Clipを作成する、キーボードショートカット検知ラッパー。
///
/// [child] のどこにフォーカスがあっても反応するが、フォーカスがテキスト
/// 入力欄（検索バー・コメント欄・タイトル編集欄など）にある場合は、通常の
/// ブラウザの貼り付け動作を優先し、クリップ新規作成のロジックは発火しない。
///
/// 選択中のページ（[selectedPageIdProvider]）が無い場合も何もしない。
/// 確認ダイアログは表示せず、即座に[ClipModel]を作成して一覧に反映する。
///
/// 使用例:
/// ```dart
/// ClipboardPasteListener(child: someWidgetTree)
/// ```
class ClipboardPasteListener extends ConsumerStatefulWidget {
  const ClipboardPasteListener({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<ClipboardPasteListener> createState() =>
      _ClipboardPasteListenerState();
}

class _ClipboardPasteListenerState
    extends ConsumerState<ClipboardPasteListener> {
  final FocusNode _focusNode = FocusNode(
    debugLabel: 'ClipboardPasteListener',
  );

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    if (event.logicalKey != LogicalKeyboardKey.keyV) {
      return KeyEventResult.ignored;
    }

    final isPasteModifierPressed =
        HardwareKeyboard.instance.isMetaPressed ||
        HardwareKeyboard.instance.isControlPressed;
    if (!isPasteModifierPressed) return KeyEventResult.ignored;

    // フォーカスがテキスト入力欄にある場合は、通常のブラウザの貼り付け
    // 動作を優先する（検索バー・コメント欄・タイトル編集欄など）。
    if (_isTextInputFocused()) return KeyEventResult.ignored;

    final selectedPageId = ref.read(selectedPageIdProvider);
    if (selectedPageId == null) return KeyEventResult.ignored;

    unawaited(_createClipFromClipboard(selectedPageId));
    return KeyEventResult.handled;
  }

  bool _isTextInputFocused() {
    final focusedContext = FocusManager.instance.primaryFocus?.context;
    if (focusedContext == null) return false;
    if (focusedContext.widget is EditableText) return true;
    return focusedContext.findAncestorWidgetOfExactType<EditableText>() !=
        null;
  }

  Future<void> _createClipFromClipboard(String pageId) async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text;
    if (text == null || text.isEmpty) return;
    if (!mounted) return;

    final now = DateTime.now();
    try {
      await ref
          .read(clipRepositoryProvider)
          .create(
            ClipModel(
              id: generateId('clip'),
              pageId: pageId,
              title: '',
              content: text,
              createdAt: now,
              updatedAt: now,
            ),
          );
      ref.invalidate(clipsByPageProvider(pageId));
      if (!mounted) return;
      showAppToast(context, 'クリップを作成しました');
    } catch (_) {
      if (!mounted) return;
      showAppToast(context, 'クリップの作成に失敗しました');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Focus(
      focusNode: _focusNode,
      onKeyEvent: _handleKeyEvent,
      autofocus: true,
      child: widget.child,
    );
  }
}
