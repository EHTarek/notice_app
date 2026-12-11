import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'debug_switches.freezed.dart';
part 'debug_switches.g.dart';

/// One-shot switches that make the mock API misbehave on purpose.
///
/// The brief asks for "no random errors": failures only happen when a person
/// asks for them, so the error state and the rollback can be shown on demand
/// and the demo is repeatable.
@freezed
abstract class DebugSwitchState with _$DebugSwitchState {
  const factory DebugSwitchState({
    @Default(false) bool failNextLoad,
    @Default(false) bool failNextSave,
    @Default(false) bool emptyNextLoad,
  }) = _DebugSwitchState;
}

@Riverpod(keepAlive: true)
class DebugSwitches extends _$DebugSwitches {
  @override
  DebugSwitchState build() => const DebugSwitchState();

  void setFailNextLoad(bool value) =>
      state = state.copyWith(failNextLoad: value);

  void setFailNextSave(bool value) =>
      state = state.copyWith(failNextSave: value);

  void setEmptyNextLoad(bool value) =>
      state = state.copyWith(emptyNextLoad: value);

  /// Returns true once if a load failure was requested, then turns it off.
  bool takeFailNextLoad() {
    if (!state.failNextLoad) return false;
    state = state.copyWith(failNextLoad: false);
    return true;
  }

  /// Returns true once if a save failure was requested, then turns it off.
  bool takeFailNextSave() {
    if (!state.failNextSave) return false;
    state = state.copyWith(failNextSave: false);
    return true;
  }

  /// Returns true once if an empty response was requested, then turns it off.
  bool takeEmptyNextLoad() {
    if (!state.emptyNextLoad) return false;
    state = state.copyWith(emptyNextLoad: false);
    return true;
  }
}
