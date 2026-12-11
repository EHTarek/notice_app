// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'mock_notice_server.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(mockServerConfig)
final mockServerConfigProvider = MockServerConfigProvider._();

final class MockServerConfigProvider
    extends
        $FunctionalProvider<
          MockServerConfig,
          MockServerConfig,
          MockServerConfig
        >
    with $Provider<MockServerConfig> {
  MockServerConfigProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'mockServerConfigProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$mockServerConfigHash();

  @$internal
  @override
  $ProviderElement<MockServerConfig> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  MockServerConfig create(Ref ref) {
    return mockServerConfig(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(MockServerConfig value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<MockServerConfig>(value),
    );
  }
}

String _$mockServerConfigHash() => r'255d7063964ddf82b7876ad5840c14cf51eba9b7';

@ProviderFor(mockNoticeServer)
final mockNoticeServerProvider = MockNoticeServerProvider._();

final class MockNoticeServerProvider
    extends
        $FunctionalProvider<
          MockNoticeServer,
          MockNoticeServer,
          MockNoticeServer
        >
    with $Provider<MockNoticeServer> {
  MockNoticeServerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'mockNoticeServerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$mockNoticeServerHash();

  @$internal
  @override
  $ProviderElement<MockNoticeServer> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  MockNoticeServer create(Ref ref) {
    return mockNoticeServer(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(MockNoticeServer value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<MockNoticeServer>(value),
    );
  }
}

String _$mockNoticeServerHash() => r'cae7475abb31562d0f379467d7c327433704a996';
