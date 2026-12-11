import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/app_locales.dart';
import '../../../../core/settings/theme_mode_controller.dart';
import 'debug_tools_sheet.dart';

enum _MenuAction { language, system, light, dark, debug }

/// Overflow menu: language, theme, and (debug builds only) the failure
/// switches used to demo the error state and rollback.
class SettingsMenu extends ConsumerWidget {
  const SettingsMenu({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeControllerProvider);

    return PopupMenuButton<_MenuAction>(
      icon: const Icon(Icons.more_vert_rounded),
      tooltip: context.tr('settings.menu'),
      onSelected: (action) => _onSelected(context, ref, action),
      itemBuilder: (context) => [
        PopupMenuItem(
          value: _MenuAction.language,
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.translate_rounded),
            title: Text(context.tr('settings.switch_language')),
          ),
        ),
        const PopupMenuDivider(),
        for (final (action, mode, key) in [
          (_MenuAction.system, ThemeMode.system, 'settings.theme_system'),
          (_MenuAction.light, ThemeMode.light, 'settings.theme_light'),
          (_MenuAction.dark, ThemeMode.dark, 'settings.theme_dark'),
        ])
          CheckedPopupMenuItem(
            value: action,
            checked: themeMode == mode,
            child: Text(context.tr(key)),
          ),
        if (kDebugMode) ...[
          const PopupMenuDivider(),
          PopupMenuItem(
            value: _MenuAction.debug,
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.bug_report_outlined),
              title: Text(context.tr('settings.debug_tools')),
            ),
          ),
        ],
      ],
    );
  }

  void _onSelected(BuildContext context, WidgetRef ref, _MenuAction action) {
    final theme = ref.read(themeModeControllerProvider.notifier);
    switch (action) {
      case _MenuAction.language:
        final next = context.locale == AppLocales.bangla
            ? AppLocales.english
            : AppLocales.bangla;
        unawaited(context.setLocale(next));
      case _MenuAction.system:
        unawaited(theme.set(ThemeMode.system));
      case _MenuAction.light:
        unawaited(theme.set(ThemeMode.light));
      case _MenuAction.dark:
        unawaited(theme.set(ThemeMode.dark));
      case _MenuAction.debug:
        unawaited(
          showModalBottomSheet<void>(
            context: context,
            showDragHandle: true,
            builder: (_) => const DebugToolsSheet(),
          ),
        );
    }
  }
}
