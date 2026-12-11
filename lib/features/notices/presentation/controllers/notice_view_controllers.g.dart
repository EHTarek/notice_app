// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notice_view_controllers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The active filter chip.

@ProviderFor(NoticeFilterSelection)
final noticeFilterSelectionProvider = NoticeFilterSelectionProvider._();

/// The active filter chip.
final class NoticeFilterSelectionProvider
    extends $NotifierProvider<NoticeFilterSelection, NoticeFilter> {
  /// The active filter chip.
  NoticeFilterSelectionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticeFilterSelectionProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticeFilterSelectionHash();

  @$internal
  @override
  NoticeFilterSelection create() => NoticeFilterSelection();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NoticeFilter value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NoticeFilter>(value),
    );
  }
}

String _$noticeFilterSelectionHash() =>
    r'174adaa06115fa4e76db35898de060b2ece74bb5';

/// The active filter chip.

abstract class _$NoticeFilterSelection extends $Notifier<NoticeFilter> {
  NoticeFilter build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<NoticeFilter, NoticeFilter>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<NoticeFilter, NoticeFilter>,
              NoticeFilter,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Which notice is open in place. Only one at a time, so the list stays
/// scannable and the open card is never far from the student's thumb.

@ProviderFor(ExpandedNotice)
final expandedNoticeProvider = ExpandedNoticeProvider._();

/// Which notice is open in place. Only one at a time, so the list stays
/// scannable and the open card is never far from the student's thumb.
final class ExpandedNoticeProvider
    extends $NotifierProvider<ExpandedNotice, String?> {
  /// Which notice is open in place. Only one at a time, so the list stays
  /// scannable and the open card is never far from the student's thumb.
  ExpandedNoticeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'expandedNoticeProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$expandedNoticeHash();

  @$internal
  @override
  ExpandedNotice create() => ExpandedNotice();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String?>(value),
    );
  }
}

String _$expandedNoticeHash() => r'34ab53b1a38b58e38726d7c51629d55a52042fa0';

/// Which notice is open in place. Only one at a time, so the list stays
/// scannable and the open card is never far from the student's thumb.

abstract class _$ExpandedNotice extends $Notifier<String?> {
  String? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<String?, String?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<String?, String?>,
              String?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The notices to draw for the active filter.
///
/// The open notice always stays in the list, even once it no longer matches.
/// Otherwise opening a notice under "Unread" would mark it read and make it
/// vanish mid-read.

@ProviderFor(visibleNotices)
final visibleNoticesProvider = VisibleNoticesProvider._();

/// The notices to draw for the active filter.
///
/// The open notice always stays in the list, even once it no longer matches.
/// Otherwise opening a notice under "Unread" would mark it read and make it
/// vanish mid-read.

final class VisibleNoticesProvider
    extends $FunctionalProvider<List<Notice>, List<Notice>, List<Notice>>
    with $Provider<List<Notice>> {
  /// The notices to draw for the active filter.
  ///
  /// The open notice always stays in the list, even once it no longer matches.
  /// Otherwise opening a notice under "Unread" would mark it read and make it
  /// vanish mid-read.
  VisibleNoticesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'visibleNoticesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$visibleNoticesHash();

  @$internal
  @override
  $ProviderElement<List<Notice>> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  List<Notice> create(Ref ref) {
    return visibleNotices(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<Notice> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<Notice>>(value),
    );
  }
}

String _$visibleNoticesHash() => r'8b423ff16a695db85e407935c308bafb1d6e4779';

/// The unread badge. Derived from the list, so it updates in the same frame
/// as the optimistic change.

@ProviderFor(unreadCount)
final unreadCountProvider = UnreadCountProvider._();

/// The unread badge. Derived from the list, so it updates in the same frame
/// as the optimistic change.

final class UnreadCountProvider extends $FunctionalProvider<int, int, int>
    with $Provider<int> {
  /// The unread badge. Derived from the list, so it updates in the same frame
  /// as the optimistic change.
  UnreadCountProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'unreadCountProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$unreadCountHash();

  @$internal
  @override
  $ProviderElement<int> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  int create(Ref ref) {
    return unreadCount(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$unreadCountHash() => r'5b9831b488905040dea05c7d28e10a5d4e75cc92';

/// Whether "Mark all read" can be pressed right now.

@ProviderFor(canMarkAllRead)
final canMarkAllReadProvider = CanMarkAllReadProvider._();

/// Whether "Mark all read" can be pressed right now.

final class CanMarkAllReadProvider extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Whether "Mark all read" can be pressed right now.
  CanMarkAllReadProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'canMarkAllReadProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$canMarkAllReadHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return canMarkAllRead(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$canMarkAllReadHash() => r'840d1d40a85a2ccc36fed979ec5d715275606139';
