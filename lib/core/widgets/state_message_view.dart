import 'package:flutter/material.dart';

import '../theme/theme_context.dart';

/// Centered illustration + title + body (+ optional action), used for the
/// empty, "all caught up" and error states.
///
/// It is always scrollable so a [RefreshIndicator] above it still works:
/// pull-to-refresh is the natural way out of an empty screen.
class StateMessageView extends StatelessWidget {
  const StateMessageView({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.iconColor,
    this.iconBackground,
    this.action,
  });

  final IconData icon;
  final String title;
  final String message;
  final Color? iconColor;
  final Color? iconBackground;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final colors = context.colors;

    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: spacing.xxl),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ExcludeSemantics(
                  child: Container(
                    width: spacing.stateIllustration,
                    height: spacing.stateIllustration,
                    decoration: BoxDecoration(
                      color: iconBackground ?? colors.primaryContainer,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      icon,
                      size: spacing.stateIllustration / 2.2,
                      color: iconColor ?? colors.primary,
                    ),
                  ),
                ),
                SizedBox(height: spacing.lg),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: context.textStyles.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: spacing.xs),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: context.textStyles.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                if (action != null) ...[SizedBox(height: spacing.lg), action!],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
