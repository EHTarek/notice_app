// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notice_board_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Owns the notice list and every change to it.
///
/// Read changes are *optimistic*: state flips first, then the server is told.
/// If the server says no, exactly the notices this call changed are flipped
/// back. That is what makes the unread badge count down "at once" while
/// still being honest when a save fails.

@ProviderFor(NoticeBoard)
final noticeBoardProvider = NoticeBoardProvider._();

/// Owns the notice list and every change to it.
///
/// Read changes are *optimistic*: state flips first, then the server is told.
/// If the server says no, exactly the notices this call changed are flipped
/// back. That is what makes the unread badge count down "at once" while
/// still being honest when a save fails.
final class NoticeBoardProvider
    extends $AsyncNotifierProvider<NoticeBoard, NoticeBoardState> {
  /// Owns the notice list and every change to it.
  ///
  /// Read changes are *optimistic*: state flips first, then the server is told.
  /// If the server says no, exactly the notices this call changed are flipped
  /// back. That is what makes the unread badge count down "at once" while
  /// still being honest when a save fails.
  NoticeBoardProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticeBoardProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticeBoardHash();

  @$internal
  @override
  NoticeBoard create() => NoticeBoard();
}

String _$noticeBoardHash() => r'a667b7af6c00104820627c96496bbf5ecf91b9f5';

/// Owns the notice list and every change to it.
///
/// Read changes are *optimistic*: state flips first, then the server is told.
/// If the server says no, exactly the notices this call changed are flipped
/// back. That is what makes the unread badge count down "at once" while
/// still being honest when a save fails.

abstract class _$NoticeBoard extends $AsyncNotifier<NoticeBoardState> {
  FutureOr<NoticeBoardState> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<NoticeBoardState>, NoticeBoardState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<NoticeBoardState>, NoticeBoardState>,
              AsyncValue<NoticeBoardState>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
