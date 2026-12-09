import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../notice_labels.dart';

/// The unread count next to the title. Hidden at zero.
class UnreadBadge extends StatelessWidget {
  const UnreadBadge({super.key, required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    if (count == 0) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;
    final digits = context.number(count);
    return Semantics(
      label: context.tr('notices.unread_badge', args: [digits]),
      liveRegion: true,
      excludeSemantics: true,
      child: DecoratedBox(
        key: const ValueKey('unread-badge'),
        decoration: BoxDecoration(
          color: scheme.primary,
          borderRadius: AppRadius.allFull,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.xxs,
          ),
          child: Text(
            digits,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: scheme.onPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}
