import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/theme_context.dart';
import '../../../../core/widgets/skeleton_box.dart';

/// Placeholder rows shaped like real notices (icon tile + two lines), so the
/// layout doesn't jump when data arrives.
class NoticeListSkeleton extends StatelessWidget {
  const NoticeListSkeleton({super.key, this.rows = 5});

  final int rows;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    return Semantics(
      label: context.tr('notices.loading_semantics'),
      liveRegion: true,
      child: ExcludeSemantics(
        child: SkeletonPulse(
          child: ListView.separated(
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.all(spacing.lg),
            itemCount: rows,
            separatorBuilder: (_, _) => SizedBox(height: spacing.lg),
            itemBuilder: (context, _) => Row(
              children: [
                SkeletonBox(
                  width: spacing.iconTile + spacing.xs,
                  height: spacing.iconTile + spacing.xs,
                  radius: spacing.radiusMd,
                ),
                SizedBox(width: spacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SkeletonBox(height: spacing.md),
                      SizedBox(height: spacing.sm),
                      FractionallySizedBox(
                        widthFactor: 0.55,
                        child: SkeletonBox(height: spacing.md),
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
