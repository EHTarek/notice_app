// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dio_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The single [Dio] client.
///
/// Its transport is swapped for [MockNoticeServer], so the rest of the stack
/// (interceptors, status codes, JSON decoding, `DioException`s) runs exactly
/// as it would against a real backend. Moving to a real API means deleting
/// one line here.

@ProviderFor(dio)
final dioProvider = DioProvider._();

/// The single [Dio] client.
///
/// Its transport is swapped for [MockNoticeServer], so the rest of the stack
/// (interceptors, status codes, JSON decoding, `DioException`s) runs exactly
/// as it would against a real backend. Moving to a real API means deleting
/// one line here.

final class DioProvider extends $FunctionalProvider<Dio, Dio, Dio>
    with $Provider<Dio> {
  /// The single [Dio] client.
  ///
  /// Its transport is swapped for [MockNoticeServer], so the rest of the stack
  /// (interceptors, status codes, JSON decoding, `DioException`s) runs exactly
  /// as it would against a real backend. Moving to a real API means deleting
  /// one line here.
  DioProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'dioProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$dioHash();

  @$internal
  @override
  $ProviderElement<Dio> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Dio create(Ref ref) {
    return dio(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Dio value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Dio>(value),
    );
  }
}

String _$dioHash() => r'3f1b3a3a0d6a1afa0ae6720d6ab081afd2ff76fd';
