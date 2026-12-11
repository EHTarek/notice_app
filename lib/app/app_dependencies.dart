import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:shared_preferences/shared_preferences.dart';

import '../core/storage/shared_preferences_provider.dart';
import '../features/notices/data/repositories/notices_repository_impl.dart';
import '../features/notices/domain/repositories/notices_repository.dart';

/// The composition root: the only file that connects a domain interface to
/// its data-layer implementation.
///
/// Because the binding happens here, presentation code imports only
/// `domain/` and tests can swap in a fake repository with one override.
List<Override> appDependencies(SharedPreferences preferences) => [
  sharedPreferencesProvider.overrideWithValue(preferences),
  noticesRepositoryProvider.overrideWith(
    (ref) => ref.watch(noticesRepositoryImplProvider),
  ),
];
