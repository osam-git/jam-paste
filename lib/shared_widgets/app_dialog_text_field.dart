import 'package:flutter/material.dart';

/// ダイアログ内で使うテキスト入力欄。
///
/// showDialogの外側でTextEditingControllerを生成してすぐにdisposeすると、
/// ダイアログの閉じるアニメーション中に「disposed後に使用された」
/// エラーが発生することがあるため、このWidget自身のStateでコントローラーの
/// 生成・破棄を管理する。入力値は[onChanged]で呼び出し元に伝える。
///
/// 使用例:
/// ```dart
/// var name = '';
/// AppDialogTextField(
///   hintText: 'フォルダ名を入力',
///   autofocus: true,
///   onChanged: (value) => name = value,
/// )
/// ```
class AppDialogTextField extends StatefulWidget {
  const AppDialogTextField({
    super.key,
    required this.onChanged,
    this.initialValue = '',
    this.hintText,
    this.autofocus = false,
    this.maxLines = 1,
  });

  final ValueChanged<String> onChanged;
  final String initialValue;
  final String? hintText;
  final bool autofocus;
  final int? maxLines;

  @override
  State<AppDialogTextField> createState() => _AppDialogTextFieldState();
}

class _AppDialogTextFieldState extends State<AppDialogTextField> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      autofocus: widget.autofocus,
      maxLines: widget.maxLines,
      decoration: InputDecoration(hintText: widget.hintText),
      onChanged: widget.onChanged,
    );
  }
}
