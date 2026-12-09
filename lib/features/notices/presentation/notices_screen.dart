import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/state_message.dart';
import '../domain/notice.dart';
import 'notice_labels.dart';
import 'notices_controller.dart';
import 'notices_state.dart';
import 'widgets/notice_card.dart';
import 'widgets/notice_filters.dart';
import 'widgets/notice_skeleton.dart';
import 'widgets/notices_menu.dart';
import 'widgets/unread_badge.dart';

/// The app's only screen.
class NoticesScreen extends ConsumerWidget {
  const NoticesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(noticesControllerProvider);
    final controller = ref.read(noticesControllerProvider.notifier);
    ref.listen(noticesControllerProvider.select((s) => s.event), (
      previous,
      event,
    ) {
      if (event != null && !identical(previous, event)) {
        _showEvent(context, ref, event);
      }
    });

    final showChrome =
        state.status == LoadStatus.ready && state.confirmed.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: AppSpacing.lg,
        title: Row(
          children: [
            Flexible(
              child: Semantics(
                header: true,
                child: Text(
                  context.tr('notices.title'),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            UnreadBadge(count: showChrome ? state.unreadCount : 0),
          ],
        ),
        actions: [
          if (showChrome)
            _MarkAllReadButton(
              onPressed: state.canMarkAllRead ? controller.markAllRead : null,
            ),
          const NoticesMenu(),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (showChrome) ...[
              NoticeFilters(
                filter: state.filter,
                category: state.category,
                onFilter: controller.setFilter,
                onCategory: controller.toggleCategory,
              ),
              const SizedBox(height: AppSpacing.xs),
            ],
            Expanded(child: _Body(state: state)),
          ],
        ),
      ),
    );
  }

  void _showEvent(BuildContext context, WidgetRef ref, NoticeEvent event) {
    final messenger = ScaffoldMessenger.of(context);
    final controller = ref.read(noticesControllerProvider.notifier);
    // One snackbar at a time, never a queue.
    messenger.hideCurrentSnackBar();
    switch (event) {
      case SaveFailedEvent(:final kind):
        final shown = messenger.showSnackBar(
          SnackBar(
            key: const ValueKey('save-failed-snackbar'),
            content: Text(context.saveFailureText(kind)),
            duration: const Duration(seconds: 8),
            persist: false,
            action: SnackBarAction(
              label: context.tr('action.retry'),
              onPressed: () =>
                  ref.read(noticesControllerProvider.notifier).retryFailed(),
            ),
          ),
        );
        // Replaced by a newer snackbar: keep the failures, the newer one
        // covers them. Timed out or swiped away: let them go.
        shown.closed.then((reason) {
          if (reason == SnackBarClosedReason.timeout ||
              reason == SnackBarClosedReason.swipe ||
              reason == SnackBarClosedReason.dismiss) {
            controller.forgetFailures();
          }
        });
      case RefreshFailedEvent(:final failure):
        final shown = messenger.showSnackBar(
          SnackBar(
            key: const ValueKey('refresh-failed-snackbar'),
            content: Text(context.refreshFailureText(failure)),
            duration: const Duration(seconds: 6),
            persist: false,
            action: SnackBarAction(
              label: context.tr('action.retry'),
              onPressed: () =>
                  ref.read(noticesControllerProvider.notifier).refresh(),
            ),
          ),
        );
        _remindAfter(context, ref, shown);
    }
  }
}

class _MarkAllReadButton extends StatelessWidget {
  const _MarkAllReadButton({required this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final label = context.tr('notices.mark_all_read');
    // On a narrow phone with large text the words don't fit beside the
    // title, so the same action becomes an icon with a tooltip.
    final narrow =
        MediaQuery.sizeOf(context).width < 400 &&
        MediaQuery.textScalerOf(context).scale(1) > 1.2;
    if (narrow) {
      return IconButton(
        key: const ValueKey('mark-all-read'),
        tooltip: label,
        onPressed: onPressed,
        icon: const Icon(Icons.done_all_rounded),
      );
    }
    return TextButton(
      key: const ValueKey('mark-all-read'),
      onPressed: onPressed,
      child: Text(label),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.state});

  final NoticesState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(noticesControllerProvider.notifier);

    if (state.status == LoadStatus.loading) {
      return const NoticeSkeletonList();
    }

    final Widget child;
    if (state.status == LoadStatus.failed) {
      child = StateMessage(
        key: const ValueKey('error-view'),
        icon: Icons.warning_amber_rounded,
        tone: StateTone.problem,
        title: context.tr('error.load_title'),
        body: context.loadFailureText(state.loadFailure!),
        actionLabel: context.tr('action.retry'),
        onAction: controller.retry,
      );
    } else if (state.confirmed.isEmpty) {
      child = StateMessage(
        key: const ValueKey('empty-view'),
        icon: Icons.campaign_rounded,
        title: context.tr('empty.title'),
        body: context.tr('empty.body'),
      );
    } else if (state.visible.isEmpty) {
      child = state.filter == ReadFilter.unread
          ? StateMessage(
              key: const ValueKey('caught-up-view'),
              icon: Icons.celebration_rounded,
              tone: StateTone.happy,
              title: context.tr('empty.caught_up_title'),
              body: context.tr('empty.caught_up_body'),
            )
          : StateMessage(
              key: const ValueKey('category-empty-view'),
              icon: Icons.filter_alt_off_rounded,
              title: context.tr('empty.category_title'),
              body: context.tr('empty.category_body'),
            );
    } else {
      final notices = state.visible;
      child = ListView.separated(
        key: const ValueKey('notice-list'),
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.sm,
          AppSpacing.lg,
          AppSpacing.xxl,
        ),
        itemCount: notices.length,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
        itemBuilder: (context, index) {
          final notice = notices[index];
          void toggle() => _toggleRead(context, ref, notice);
          return Dismissible(
            key: ValueKey('swipe-${notice.id}'),
            // The card never leaves: a swipe flips read state and snaps back.
            confirmDismiss: (_) async {
              toggle();
              return false;
            },
            background: _SwipeBackground(
              isRead: notice.isRead,
              alignment: AlignmentDirectional.centerStart,
            ),
            secondaryBackground: _SwipeBackground(
              isRead: notice.isRead,
              alignment: AlignmentDirectional.centerEnd,
            ),
            child: NoticeCard(
              key: ValueKey('notice-${notice.id}'),
              notice: notice,
              expanded: state.expandedId == notice.id,
              onTap: () => controller.tap(notice.id),
              onToggleRead: toggle,
              onOpenLink: notice.link == null
                  ? null
                  : () => _openLink(context, ref, notice.link!),
            ),
          );
        },
      );
    }

    return RefreshIndicator(onRefresh: controller.refresh, child: child);
  }

  /// Swipe: flip read state at once and offer Undo. Undo waits for the first
  /// save to finish, then sends the reverse.
  void _toggleRead(BuildContext context, WidgetRef ref, Notice notice) {
    final wasRead = notice.isRead;
    unawaited(
      ref
          .read(noticesControllerProvider.notifier)
          .setRead(notice.id, isRead: !wasRead),
    );
    final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
    final shown = messenger.showSnackBar(
      SnackBar(
        key: const ValueKey('undo-snackbar'),
        content: Text(
          context.tr(wasRead ? 'save.marked_unread' : 'save.marked_read'),
        ),
        duration: const Duration(seconds: 4),
        persist: false,
        action: SnackBarAction(
          label: context.tr('action.undo'),
          onPressed: () => ref
              .read(noticesControllerProvider.notifier)
              .setRead(notice.id, isRead: wasRead),
        ),
      ),
    );
    _remindAfter(context, ref, shown);
  }

  Future<void> _openLink(
    BuildContext context,
    WidgetRef ref,
    String link,
  ) async {
    final failed = context.tr('card.attachment_failed');
    final messenger = ScaffoldMessenger.of(context);
    final uri = Uri.tryParse(link);
    var opened = false;
    if (uri != null) {
      try {
        opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      } on PlatformException {
        opened = false;
      }
    }
    if (!opened && context.mounted) {
      messenger.hideCurrentSnackBar();
      final shown = messenger.showSnackBar(SnackBar(content: Text(failed)));
      _remindAfter(context, ref, shown);
    }
  }
}

/// A snackbar other than Retry may have pushed the Retry one aside (only one
/// shows at a time). When it closes by itself, ask the controller to show
/// Retry again if failed saves are still waiting. If a newer snackbar replaced
/// it instead (`hide`), that one takes over this job.
void _remindAfter(
  BuildContext context,
  WidgetRef ref,
  ScaffoldFeatureController<SnackBar, SnackBarClosedReason> shown,
) {
  shown.closed.then((reason) {
    if (reason == SnackBarClosedReason.hide || !context.mounted) return;
    ref.read(noticesControllerProvider.notifier).remindFailures();
  });
}

class _SwipeBackground extends StatelessWidget {
  const _SwipeBackground({required this.isRead, required this.alignment});

  final bool isRead;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.primary,
        borderRadius: AppRadius.allMd,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
        child: Align(
          alignment: alignment,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isRead
                    ? Icons.mark_email_unread_rounded
                    : Icons.mark_email_read_rounded,
                color: scheme.onPrimary,
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                context.tr(
                  isRead ? 'card.swipe_to_unread' : 'card.swipe_to_read',
                ),
                style: TextStyle(
                  color: scheme.onPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
