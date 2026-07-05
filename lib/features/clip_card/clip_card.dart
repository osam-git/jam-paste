import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/constants/app_spacing.dart';
import '../../models/clip_model.dart';
import '../../shared_widgets/app_button.dart';
import '../../shared_widgets/app_card.dart';
import '../../shared_widgets/app_toast.dart';
import 'clip_card_menu.dart';

/// 1件分のClipを表示するカード。
///
/// 上から「タイトル行（＋コメント／・・・メニュー）→区切り線→
/// （コメントがあれば）コメント欄→区切り線→本文」の順で構成される。
///
/// カード内のどこを押しても本文（[ClipModel.content]）がクリップボードに
/// コピーされ、Toastで通知される。ただし「＋コメント」ボタン、コメント
/// 入力欄、「・・・」メニュー、「全文を見る」リンクをクリックした場合は
/// それぞれの処理が優先され、カード全体のコピーは発火しない。
///
/// 本文の全文表示はダイアログではなく、カード自体の縦幅をその場で拡張する
/// ことで実現する。折りたたみ時は、長文・短文どちらのClipでもカードの
/// 高さが統一される（本文プレビューは3行でクリッピングされる）。
///
/// 使用例:
/// ```dart
/// ClipCard(clip: clip)
/// ```
class ClipCard extends StatefulWidget {
  const ClipCard({super.key, required this.clip});

  final ClipModel clip;

  @override
  State<ClipCard> createState() => _ClipCardState();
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

class _ClipCardState extends State<ClipCard> {
  late bool _isCommentExpanded;
  late bool _isContentExpanded;
  late final TextEditingController _commentController;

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
    _commentController = TextEditingController(text: widget.clip.comment);
  }

  @override
  void dispose() {
    _commentController.dispose();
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppCard(
      height: _isContentExpanded
          ? null
          : (_isCommentExpanded
                ? _collapsedWithCommentHeight
                : _collapsedHeight),
      onTap: _handleCopy,
      // ClipCardのみ角丸なしの直角カードにする。
      borderRadius: BorderRadius.zero,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: _headerHeight,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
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
                ),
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
          const SizedBox(height: _sectionGap),
          Divider(height: _dividerHeight, color: theme.colorScheme.outlineVariant),
          const SizedBox(height: _sectionGap),
          if (_isCommentExpanded) ...[
            SizedBox(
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
            const SizedBox(height: _sectionGap),
            Divider(
              height: _dividerHeight,
              color: theme.colorScheme.outlineVariant,
            ),
            const SizedBox(height: _sectionGap),
          ],
          _isContentExpanded
              ? _ExpandedContent(
                  content: widget.clip.content,
                  onCollapse: _toggleContentExpanded,
                )
              : _CollapsedContent(
                  content: widget.clip.content,
                  showExpandLink: _isContentLong,
                  onExpand: _toggleContentExpanded,
                ),
        ],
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
