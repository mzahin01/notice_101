import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/debug/fault_switch.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_mode.dart';
import '../notices_controller.dart';

/// Overflow menu: language, theme and the debug switch.
class NoticesMenu extends ConsumerWidget {
  const NoticesMenu({super.key});

  static const _locales = [Locale('en'), Locale('bn')];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeControllerProvider);
    return PopupMenuButton<VoidCallback>(
      key: const ValueKey('notices-menu'),
      tooltip: context.tr('notices.more'),
      onSelected: (action) => action(),
      itemBuilder: (context) => [
        _header(context, 'settings.language'),
        for (final locale in _locales)
          CheckedPopupMenuItem(
            checked: context.locale == locale,
            value: () => context.setLocale(locale),
            child: Text(context.tr('language.${locale.languageCode}')),
          ),
        const PopupMenuDivider(),
        _header(context, 'settings.theme'),
        for (final mode in ThemeMode.values)
          CheckedPopupMenuItem(
            checked: themeMode == mode,
            value: () =>
                ref.read(themeModeControllerProvider.notifier).set(mode),
            child: Text(context.tr('settings.theme_${mode.name}')),
          ),
        const PopupMenuDivider(),
        PopupMenuItem(
          key: const ValueKey('menu-debug'),
          value: () => showDebugSheet(context),
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.bug_report_outlined),
            title: Text(context.tr('settings.debug')),
          ),
        ),
      ],
    );
  }

  PopupMenuItem<VoidCallback> _header(BuildContext context, String key) =>
      PopupMenuItem(
        enabled: false,
        height: AppSpacing.xxl,
        child: Text(
          context.tr(key),
          style: Theme.of(context).textTheme.labelMedium,
        ),
      );
}

/// Two one-shot fault toggles, kept in release builds so reviewers can see
/// the error state and the rollback.
Future<void> showDebugSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (context) => const _DebugSheet(),
  );
}

class _DebugSheet extends ConsumerWidget {
  const _DebugSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final faults = ref.watch(faultSwitchProvider);
    final text = Theme.of(context).textTheme;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: AppSpacing.lg),
        child: ListenableBuilder(
          listenable: faults,
          builder: (context, _) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: AppSpacing.page,
                child: Text(context.tr('debug.title'), style: text.titleLarge),
              ),
              Padding(
                padding: AppSpacing.page,
                child: Text(
                  context.tr('debug.subtitle'),
                  style: text.bodyMedium,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              SwitchListTile(
                key: const ValueKey('debug-fail-load'),
                title: Text(context.tr('debug.fail_load')),
                subtitle: Text(context.tr('debug.fail_load_hint')),
                value: faults.failNextLoad,
                onChanged: (value) => faults.failNextLoad = value,
              ),
              SwitchListTile(
                key: const ValueKey('debug-fail-save'),
                title: Text(context.tr('debug.fail_save')),
                subtitle: Text(context.tr('debug.fail_save_hint')),
                value: faults.failNextSave,
                onChanged: (value) => faults.failNextSave = value,
              ),
              ListTile(
                key: const ValueKey('debug-reload'),
                leading: const Icon(Icons.restart_alt_rounded),
                title: Text(context.tr('debug.reload')),
                subtitle: Text(context.tr('debug.reload_hint')),
                onTap: () {
                  Navigator.of(context).pop();
                  ref.invalidate(noticesControllerProvider);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
