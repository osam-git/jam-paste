import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_spacing.dart';
import '../../models/clip_model.dart';
import '../../providers/repository_providers.dart';
import '../../shared_widgets/app_button.dart';
import '../../shared_widgets/app_card.dart';
import '../../shared_widgets/app_toast.dart';
import 'clip_actions.dart';
import 'clip_card_menu.dart';

/// コメント自動保存のデバウンス時間。入力が止まってからこの時間が経過すると
/// 保存する。
const Duration _commentSaveDebounceDuration = Duration(milliseconds: 900);

/// 1件分のClipを表示するカード。
///
/// 上から「タイトル行（＋コメント／・・・メニュー）→区切り線→
/// （コメントがあれば）コメント欄→区切り線→本文」の順で構成される。
///
/// カード内のどこを押しても本文（[ClipModel.content]）がクリップボードに
/// コピーされ、Toastで通知される。ただし「＋コメント」ボタン、コメント
/// 入力欄、タイトル、「・・・」メニュー、「全文を見る」リンクをクリック
/// した場合はそれぞれの処理が優先され、カード全体のコピーは発火しない。
///
/// タイトルはクリックすると編集可能になり、フォーカスが外れるか
/// Enterキーで確定して自動保存される。コメントは入力停止から
/// [_commentSaveDebounceDuration] 後に自動保存される（保存ボタンや
/// ダイアログは経由しない）。
///
/// 本文の全文表示はダイアログではなく、カード自体の縦幅をその場で拡張する
/// ことで実現する。折りたたみ時は、長文・短文どちらのClipでもカードの
/// 高さが統一される（本文プレビューは3行でクリッピングされる）。
///
/// 使用例:
/// ```dart
/// ClipCard(clip: clip)
/// ```
class ClipCard extends ConsumerStatefulWidget {
  const ClipCard({super.key, required this.clip});

  final ClipModel clip;

  @override
  ConsumerState<ClipCard> createState() => _ClipCardState();
}

// 本文を折りたたんだ際にトリミングされる可能性が高い（＝「全文を見る」を
// 表示する意味がある）と判断するための簡易的な閾値。
const int _longContentThreshold = 80;

const double _headerHeight = 32;
const double _commentAreaHeight = 56;
const double _contentAreaHeight = 88;
const double _dividerHeight = 1;
const double _sectionGap = AppSpacing.sm;

// AppCardのBorder.all(幅1)が上下で2px分available heightを消費するため、
// その分を見込んだ高さにしている。
const double _cardChromeHeight = AppSpacing.md * 2 + 2;

const double _baseContentSum =
    _headerHeight + _sectionGap + _dividerHeight + _sectionGap + _contentAreaHeight;
const double _commentBlockSum =
    _commentAreaHeight + _sectionGap + _dividerHeight + _sectionGap;

const double _collapsedHeight = _baseContentSum + _cardChromeHeight;
const double _collapsedWithCommentHeight =
    _baseContentSum + _commentBlockSum + _cardChromeHeight;

class _ClipCardState extends ConsumerState<ClipCard> {
  late bool _isCommentExpanded;
  late bool _isContentExpanded;
  late bool _isEditingTitle;
  late final TextEditingController _commentController;
  late final TextEditingController _titleController;
  late final FocusNode _titleFocusNode;
  Timer? _commentSaveDebounce;

  bool get _hasComment =>
      widget.clip.comment != null && widget.clip.comment!.isNotEmpty;

  bool get _isContentLong =>
      widget.clip.content.length > _longContentThreshold ||
      widget.clip.content.contains('\n');

  @override
  void initState() {
    super.initState();
    _isCommentExpanded = _hasComment;
    _isContentExpanded = false;
    _isEditingTitle = false;
    _commentController = TextEditingController(text: widget.clip.comment)
      ..addListener(_onCommentChanged);
    _titleController = TextEditingController(text: widget.clip.title);
    _titleFocusNode = FocusNode()..addListener(_onTitleFocusChanged);
  }

  @override
  void dispose() {
    // 保留中のコメント自動保存タイマーがあれば、破棄前に即座に保存する。
    if (_commentSaveDebounce?.isActive ?? false) {
      _commentSaveDebounce!.cancel();
      _flushCommentSaveOnDispose();
    }
    _commentController.dispose();
    _titleController.dispose();
    _titleFocusNode.dispose();
    super.dispose();
  }

  void _toggleComment() {
    setState(() => _isCommentExpanded = !_isCommentExpanded);
  }

  void _toggleContentExpanded() {
    setState(() => _isContentExpanded = !_isContentExpanded);
  }

  Future<void> _handleCopy() async {
    await Clipboard.setData(ClipboardData(text: widget.clip.content));
    if (!mounted) return;
    showAppToast(context, 'コピーしました');
  }

  void _startEditingTitle() {
    _titleController.text = widget.clip.title;
    setState(() => _isEditingTitle = true);
  }

  void _onTitleFocusChanged() {
    if (!_titleFocusNode.hasFocus && _isEditingTitle) {
      _commitTitleEdit();
    }
  }

  Future<void> _commitTitleEdit() async {
    final newTitle = _titleController.text.trim();
    setState(() => _isEditingTitle = false);

    if (newTitle == widget.clip.title) return;

    try {
      await updateClip(
        ref,
        widget.clip,
        title: newTitle,
        comment: widget.clip.comment,
        content: widget.clip.content,
      );
    } catch (_) {
      if (!mounted) return;
      showAppToast(context, 'タイトルの保存に失敗しました');
    }
  }

  void _onCommentChanged() {
    _commentSaveDebounce?.cancel();
    _commentSaveDebounce = Timer(
      _commentSaveDebounceDuration,
      _saveCommentIfChanged,
    );
  }

  Future<void> _saveCommentIfChanged() async {
    final newComment = _commentController.text.trim();
    final currentComment = widget.clip.comment ?? '';
    if (newComment == currentComment) return;

    try {
      await updateClip(
        ref,
        widget.clip,
        title: widget.clip.title,
        comment: newComment.isEmpty ? null : newComment,
        content: widget.clip.content,
      );
    } catch (_) {
      if (!mounted) return;
      showAppToast(context, 'コメントの保存に失敗しました');
    }
  }

  /// dispose時のフラッシュ保存。disposeを抜けた後はrefが使えなくなるため、
  /// 必要な値をここで確定させ、一覧の再取得（ref.invalidate）は行わず
  /// Repositoryへの保存だけをfire-and-forgetで実行する。
  void _flushCommentSaveOnDispose() {
    final newComment = _commentController.text.trim();
    final currentComment = widget.clip.comment ?? '';
    if (newComment == currentComment) return;

    final repository = ref.read(clipRepositoryProvider);
    final updated = widget.clip.copyWith(
      comment: newComment.isEmpty ? null : newComment,
      updatedAt: DateTime.now(),
    );
    repository.update(updated);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // 本文プレビューエリアにのみ敷く、ごく薄い背景色。タイトルエリアとの
    // 区別がひと目でつく程度に留め、モノクロームなデザイン方針に合わせて
    // colorScheme.primary（黒）からの薄いopacityで表現する
    // （ハードコードした色コードは使わない）。
    final contentBackgroundColor = theme.colorScheme.primary.withValues(
      alpha: 0.04,
    );

    return AppCard(
      height: _isContentExpanded
          ? null
          : (_isCommentExpanded
                ? _collapsedWithCommentHeight
                : _collapsedHeight),
      onTap: _handleCopy,
      // ClipCardのみ角丸なしの直角カードにする。
      borderRadius: BorderRadius.zero,
      // 区切り線・本文プレビューの背景をカード幅いっぱいに表示するため、
      // 左右のpaddingはここでは付けない（AppCard自体のデフォルト実装は
      // 変更せず、ClipCard側で明示的に上書きする）。各セクションの左右の
      // 余白は、セクションごとに個別のPaddingで付与する。
      padding: const EdgeInsets.only(top: AppSpacing.md),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: SizedBox(
              height: _headerHeight,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(child: _buildTitle(theme)),
                  AppTextButton(
                    label: _hasComment
                        ? _truncate(widget.clip.comment!, 10)
                        : '＋コメント',
                    onPressed: _toggleComment,
                  ),
                  ClipCardMenu(clip: widget.clip),
                ],
              ),
            ),
          ),
          const SizedBox(height: _sectionGap),
          Divider(height: _dividerHeight, color: theme.colorScheme.outlineVariant),
          if (_isCommentExpanded) ...[
            const SizedBox(height: _sectionGap),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: SizedBox(
                height: _commentAreaHeight,
                child: TextField(
                  controller: _commentController,
                  maxLines: null,
                  expands: true,
                  textAlignVertical: TextAlignVertical.top,
                  style: theme.textTheme.bodySmall,
                  decoration: const InputDecoration(
                    isCollapsed: true,
                    border: InputBorder.none,
                    hintText: 'コメントを入力',
                  ),
                ),
              ),
            ),
            const SizedBox(height: _sectionGap),
            Divider(
              height: _dividerHeight,
              color: theme.colorScheme.outlineVariant,
            ),
          ],
          Container(
            width: double.infinity,
            color: contentBackgroundColor,
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              _sectionGap,
              AppSpacing.md,
              AppSpacing.md,
            ),
            child: _isContentExpanded
                ? _ExpandedContent(
                    content: widget.clip.content,
                    onCollapse: _toggleContentExpanded,
                  )
                : _CollapsedContent(
                    content: widget.clip.content,
                    showExpandLink: _isContentLong,
                    onExpand: _toggleContentExpanded,
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildTitle(ThemeData theme) {
    if (_isEditingTitle) {
      return TextField(
        controller: _titleController,
        focusNode: _titleFocusNode,
        autofocus: true,
        maxLines: 1,
        style: theme.textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w600,
        ),
        decoration: const InputDecoration(
          isCollapsed: true,
          border: InputBorder.none,
          hintText: '無題のメモ',
        ),
        onSubmitted: (_) => _titleFocusNode.unfocus(),
      );
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _startEditingTitle,
      child: Text(
        widget.clip.title.isEmpty ? '無題のメモ' : widget.clip.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w600,
          color: widget.clip.title.isEmpty
              ? theme.colorScheme.onSurfaceVariant
              : null,
        ),
      ),
    );
  }
}

class _CollapsedContent extends StatelessWidget {
  const _CollapsedContent({
    required this.content,
    required this.showExpandLink,
    required this.onExpand,
  });

  final String content;
  final bool showExpandLink;
  final VoidCallback onExpand;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SizedBox(
      height: _contentAreaHeight,
      child: Stack(
        children: [
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
              child: Text(
                content,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium,
              ),
            ),
          ),
          if (showExpandLink)
            Positioned(
              right: 0,
              bottom: 0,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onExpand,
                child: Text(
                  '全文を見る ›',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ExpandedContent extends StatelessWidget {
  const _ExpandedContent({required this.content, required this.onCollapse});

  final String content;
  final VoidCallback onCollapse;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            content,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.xs),
          Align(
            alignment: Alignment.centerRight,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onCollapse,
              child: Text(
                '折りたたむ ‹',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String _truncate(String value, int maxLength) {
  if (value.length <= maxLength) return value;
  return '${value.substring(0, maxLength)}…';
}
