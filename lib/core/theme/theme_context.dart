import 'package:flutter/material.dart';

import 'app_spacing.dart';
import 'notice_colors.dart';

/// Short, typed access to theme values so widgets never fall back to
/// literals because `Theme.of(context).extension<...>()!` was too noisy.
extension ThemeContext on BuildContext {
  ThemeData get theme => Theme.of(this);
  ColorScheme get colors => Theme.of(this).colorScheme;
  TextTheme get textStyles => Theme.of(this).textTheme;
  AppSpacing get spacing => Theme.of(this).extension<AppSpacing>()!;
  NoticeColors get noticeColors => Theme.of(this).extension<NoticeColors>()!;
}
