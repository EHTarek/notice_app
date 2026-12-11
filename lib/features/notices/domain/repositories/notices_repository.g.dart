// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notices_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Declared here (domain) but implemented in the data layer and wired up in
/// `lib/app/app_dependencies.dart`.
///
/// This is what lets screens and controllers depend on the *interface* only,
/// so the presentation layer never imports `data/`.

@ProviderFor(noticesRepository)
final noticesRepositoryProvider = NoticesRepositoryProvider._();

/// Declared here (domain) but implemented in the data layer and wired up in
/// `lib/app/app_dependencies.dart`.
///
/// This is what lets screens and controllers depend on the *interface* only,
/// so the presentation layer never imports `data/`.

final class NoticesRepositoryProvider
    extends
        $FunctionalProvider<
          NoticesRepository,
          NoticesRepository,
          NoticesRepository
        >
    with $Provider<NoticesRepository> {
  /// Declared here (domain) but implemented in the data layer and wired up in
  /// `lib/app/app_dependencies.dart`.
  ///
  /// This is what lets screens and controllers depend on the *interface* only,
  /// so the presentation layer never imports `data/`.
  NoticesRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticesRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticesRepositoryHash();

  @$internal
  @override
  $ProviderElement<NoticesRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  NoticesRepository create(Ref ref) {
    return noticesRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NoticesRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NoticesRepository>(value),
    );
  }
}

String _$noticesRepositoryHash() => r'2721932539ff4fa09bd6a6289a52faa6e59fa38b';
