import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/debug/debug_switches.dart';
import '../../../../core/theme/theme_context.dart';

/// The "small debug switch" from the brief: make the next load or save fail
/// once (or come back empty) so every state can be shown on demand.
class DebugToolsSheet extends ConsumerWidget {
  const DebugToolsSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final switches = ref.watch(debugSwitchesProvider);
    final notifier = ref.read(debugSwitchesProvider.notifier);
    final spacing = context.spacing;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(bottom: spacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: spacing.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.tr('debug.title'),
                    style: context.textStyles.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: spacing.xs),
                  Text(
                    context.tr('debug.subtitle'),
                    style: context.textStyles.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: spacing.sm),
            SwitchListTile(
              value: switches.failNextLoad,
              onChanged: notifier.setFailNextLoad,
              title: Text(context.tr('debug.fail_next_load')),
              subtitle: Text(context.tr('debug.fail_next_load_hint')),
            ),
            SwitchListTile(
              value: switches.failNextSave,
              onChanged: notifier.setFailNextSave,
              title: Text(context.tr('debug.fail_next_save')),
              subtitle: Text(context.tr('debug.fail_next_save_hint')),
            ),
            SwitchListTile(
              value: switches.emptyNextLoad,
              onChanged: notifier.setEmptyNextLoad,
              title: Text(context.tr('debug.empty_next_load')),
              subtitle: Text(context.tr('debug.empty_next_load_hint')),
            ),
          ],
        ),
      ),
    );
  }
}
