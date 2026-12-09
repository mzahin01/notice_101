import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/notice.dart';
import '../notice_labels.dart';
import '../notices_state.dart';

/// All / Unread chips, then a scrolling row of category chips.
class NoticeFilters extends StatelessWidget {
  const NoticeFilters({
    super.key,
    required this.filter,
    required this.category,
    required this.onFilter,
    required this.onCategory,
  });

  final ReadFilter filter;
  final NoticeCategory? category;
  final ValueChanged<ReadFilter> onFilter;
  final ValueChanged<NoticeCategory> onCategory;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: AppSpacing.page,
          child: Semantics(
            label: context.tr('filter.label'),
            container: true,
            child: Wrap(
              spacing: AppSpacing.sm,
              children: [
                for (final option in ReadFilter.values)
                  _Chip(
                    key: ValueKey('filter-${option.name}'),
                    label: context.tr('filter.${option.name}'),
                    selected: filter == option,
                    onTap: () => onFilter(option),
                  ),
              ],
            ),
          ),
        ),
        Semantics(
          label: context.tr('filter.category_label'),
          container: true,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: AppSpacing.page,
            child: Row(
              children: [
                for (final option in NoticeCategory.values) ...[
                  _Chip(
                    key: ValueKey('category-${option.name}'),
                    label: context.categoryName(option),
                    selected: category == option,
                    onTap: () => onCategory(option),
                    outlined: true,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.outlined = false,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  /// Category chips read as a second, quieter group.
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colors = context.colors;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: outlined,
      onSelected: (_) => onTap(),
      labelStyle: TextStyle(
        color: selected ? scheme.onPrimary : colors.text,
        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
      ),
      checkmarkColor: scheme.onPrimary,
      backgroundColor: outlined ? colors.canvas : colors.card,
    );
  }
}
