import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/semantics.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/notice.dart';
import '../notice_labels.dart';

/// One notice. Collapsed it shows a two-line preview; expanded, the full text.
///
/// Unread never relies on colour alone: the title is bold, and there is a dot
/// plus a "New" label, on top of the tinted background.
class NoticeCard extends StatelessWidget {
  const NoticeCard({
    super.key,
    required this.notice,
    required this.expanded,
    required this.onTap,
    this.onToggleRead,
    this.onOpenLink,
  });

  final Notice notice;
  final bool expanded;
  final VoidCallback onTap;

  /// Swipe's twin for screen readers, offered as a custom action.
  final VoidCallback? onToggleRead;

  /// Opens the attachment. The chip only shows when the notice has a link.
  final VoidCallback? onOpenLink;

  static const _expandDuration = Duration(milliseconds: 200);

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = Theme.of(context).textTheme;
    final unread = !notice.isRead;
    final lang = context.languageCode;
    final title = notice.title(lang);
    final meta =
        '${context.noticeTime(notice.publishedAt)} · '
        '${context.categoryName(notice.category)}';
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Material(
      color: unread ? colors.unreadCard : colors.card,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.allMd,
        side: BorderSide(
          color: unread ? colors.unreadAccent : colors.outline,
          width: unread ? 1.5 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _summary(context, colors, text, unread, title, meta, lang),
          if (notice.link != null && onOpenLink != null)
            AnimatedSize(
              duration: reduceMotion ? Duration.zero : _expandDuration,
              curve: Curves.easeOut,
              alignment: Alignment.topCenter,
              child: expanded
                  ? Padding(
                      padding: const EdgeInsetsDirectional.only(
                        start:
                            AppSpacing.md + AppSpacing.iconTile + AppSpacing.md,
                        end: AppSpacing.md,
                        bottom: AppSpacing.md,
                      ),
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: ActionChip(
                          key: ValueKey('attachment-${notice.id}'),
                          avatar: const Icon(Icons.attach_file_rounded),
                          label: Text(context.tr('card.attachment')),
                          onPressed: onOpenLink,
                        ),
                      ),
                    )
                  : const SizedBox(width: double.infinity),
            ),
        ],
      ),
    );
  }

  Widget _summary(
    BuildContext context,
    AppColors colors,
    TextTheme text,
    bool unread,
    String title,
    String meta,
    String lang,
  ) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      container: true,
      button: true,
      expanded: expanded,
      label: [
        title,
        context.tr(unread ? 'card.unread' : 'card.read'),
        context.tr(expanded ? 'card.expanded' : 'card.collapsed'),
      ].join(', '),
      onTapHint: context.tr(expanded ? 'card.close_hint' : 'card.open_hint'),
      customSemanticsActions: {
        CustomSemanticsAction(
          label: context.tr(
            unread ? 'card.swipe_to_read' : 'card.swipe_to_unread',
          ),
        ): ?onToggleRead,
      },
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSpacing.minTouch),
          child: Padding(
            padding: AppSpacing.card,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _IconTile(category: notice.category, unread: unread),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: ExcludeSemantics(
                              child: Text(
                                title,
                                style: text.titleSmall?.copyWith(
                                  color: unread || expanded
                                      ? colors.text
                                      : colors.textQuiet,
                                  fontWeight: unread
                                      ? FontWeight.w700
                                      : FontWeight.w400,
                                ),
                              ),
                            ),
                          ),
                          if (unread) ...[
                            const SizedBox(width: AppSpacing.sm),
                            const _NewLabel(),
                          ],
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        meta,
                        style: text.bodySmall?.copyWith(
                          color: colors.textQuiet,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      AnimatedSize(
                        duration: reduceMotion
                            ? Duration.zero
                            : _expandDuration,
                        curve: Curves.easeOut,
                        alignment: Alignment.topCenter,
                        child: Text(
                          notice.body(lang),
                          key: ValueKey('body-${notice.id}-$expanded'),
                          maxLines: expanded ? null : 2,
                          overflow: expanded
                              ? TextOverflow.visible
                              : TextOverflow.ellipsis,
                          style: text.bodyMedium?.copyWith(
                            color: expanded ? colors.text : colors.textQuiet,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A dot and the word "New". Read by screen readers via the card label.
class _NewLabel extends StatelessWidget {
  const _NewLabel();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ExcludeSemantics(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: colors.unreadAccent,
              shape: BoxShape.circle,
            ),
            child: const SizedBox.square(dimension: AppSpacing.dot),
          ),
          const SizedBox(width: AppSpacing.xs),
          Text(
            context.tr('card.new'),
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: colors.accentText,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _IconTile extends StatelessWidget {
  const _IconTile({required this.category, required this.unread});

  final NoticeCategory category;
  final bool unread;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: unread ? colors.card : colors.iconTile,
        borderRadius: AppRadius.allMd,
      ),
      child: SizedBox.square(
        dimension: AppSpacing.iconTile,
        child: Icon(
          categoryIcon(category),
          size: AppSpacing.xl,
          color: unread ? colors.unreadAccent : colors.textQuiet,
        ),
      ),
    );
  }
}
