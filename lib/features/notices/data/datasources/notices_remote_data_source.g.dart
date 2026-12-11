// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notices_remote_data_source.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(noticesRemoteDataSource)
final noticesRemoteDataSourceProvider = NoticesRemoteDataSourceProvider._();

final class NoticesRemoteDataSourceProvider
    extends
        $FunctionalProvider<
          NoticesRemoteDataSource,
          NoticesRemoteDataSource,
          NoticesRemoteDataSource
        >
    with $Provider<NoticesRemoteDataSource> {
  NoticesRemoteDataSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticesRemoteDataSourceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticesRemoteDataSourceHash();

  @$internal
  @override
  $ProviderElement<NoticesRemoteDataSource> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  NoticesRemoteDataSource create(Ref ref) {
    return noticesRemoteDataSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NoticesRemoteDataSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NoticesRemoteDataSource>(value),
    );
  }
}

String _$noticesRemoteDataSourceHash() =>
    r'42ed125ed1213ea643d450cd9e9fb3c11284870c';
