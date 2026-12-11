// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'shared_preferences_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The app-wide [SharedPreferences] instance.
///
/// It is created once in `main()` (it needs an `await`) and injected with an
/// override, so every reader gets it synchronously instead of dealing with a
/// `FutureProvider` for something that is always ready before `runApp`.

@ProviderFor(sharedPreferences)
final sharedPreferencesProvider = SharedPreferencesProvider._();

/// The app-wide [SharedPreferences] instance.
///
/// It is created once in `main()` (it needs an `await`) and injected with an
/// override, so every reader gets it synchronously instead of dealing with a
/// `FutureProvider` for something that is always ready before `runApp`.

final class SharedPreferencesProvider
    extends
        $FunctionalProvider<
          SharedPreferences,
          SharedPreferences,
          SharedPreferences
        >
    with $Provider<SharedPreferences> {
  /// The app-wide [SharedPreferences] instance.
  ///
  /// It is created once in `main()` (it needs an `await`) and injected with an
  /// override, so every reader gets it synchronously instead of dealing with a
  /// `FutureProvider` for something that is always ready before `runApp`.
  SharedPreferencesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sharedPreferencesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sharedPreferencesHash();

  @$internal
  @override
  $ProviderElement<SharedPreferences> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SharedPreferences create(Ref ref) {
    return sharedPreferences(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SharedPreferences value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SharedPreferences>(value),
    );
  }
}

String _$sharedPreferencesHash() => r'08638d546ddd4200bac8490c51a108653a98e585';
