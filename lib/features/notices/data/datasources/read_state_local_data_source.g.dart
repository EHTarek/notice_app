// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'read_state_local_data_source.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(readStateLocalDataSource)
final readStateLocalDataSourceProvider = ReadStateLocalDataSourceProvider._();

final class ReadStateLocalDataSourceProvider
    extends
        $FunctionalProvider<
          ReadStateLocalDataSource,
          ReadStateLocalDataSource,
          ReadStateLocalDataSource
        >
    with $Provider<ReadStateLocalDataSource> {
  ReadStateLocalDataSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'readStateLocalDataSourceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$readStateLocalDataSourceHash();

  @$internal
  @override
  $ProviderElement<ReadStateLocalDataSource> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ReadStateLocalDataSource create(Ref ref) {
    return readStateLocalDataSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ReadStateLocalDataSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ReadStateLocalDataSource>(value),
    );
  }
}

String _$readStateLocalDataSourceHash() =>
    r'2b0af8d1b7955e220b500727c787dc673116634e';
