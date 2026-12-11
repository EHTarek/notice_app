import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'shared_preferences_provider.g.dart';

/// The app-wide [SharedPreferences] instance.
///
/// It is created once in `main()` (it needs an `await`) and injected with an
/// override, so every reader gets it synchronously instead of dealing with a
/// `FutureProvider` for something that is always ready before `runApp`.
@Riverpod(keepAlive: true)
SharedPreferences sharedPreferences(Ref ref) {
  throw UnimplementedError(
    'sharedPreferencesProvider must be overridden in main() / tests.',
  );
}
