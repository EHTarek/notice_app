import 'package:flutter/material.dart';

/// Semantic colours that have no natural slot in [ColorScheme].
///
/// Named by *meaning* (skeleton, read fade, error tint) so widgets don't
/// reach for raw palette values. Read it with `context.noticeColors`.
@immutable
class NoticeColors extends ThemeExtension<NoticeColors> {
  const NoticeColors({
    required this.skeleton,
    required this.errorTint,
    required this.readOpacity,
  });

  /// Fill for loading placeholders.
  final Color skeleton;

  /// Soft background behind the error illustration.
  final Color errorTint;

  /// How far read notices fade back. Opacity (not a colour swap) keeps the
  /// card's hierarchy intact while visibly lowering its weight.
  final double readOpacity;

  @override
  NoticeColors copyWith({
    Color? skeleton,
    Color? errorTint,
    double? readOpacity,
  }) {
    return NoticeColors(
      skeleton: skeleton ?? this.skeleton,
      errorTint: errorTint ?? this.errorTint,
      readOpacity: readOpacity ?? this.readOpacity,
    );
  }

  @override
  NoticeColors lerp(ThemeExtension<NoticeColors>? other, double t) {
    if (other is! NoticeColors) return this;
    return NoticeColors(
      skeleton: Color.lerp(skeleton, other.skeleton, t)!,
      errorTint: Color.lerp(errorTint, other.errorTint, t)!,
      readOpacity: readOpacity + (other.readOpacity - readOpacity) * t,
    );
  }
}
