import 'dart:convert';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/storage/shared_preferences_provider.dart';

part 'read_state_local_data_source.g.dart';

/// Remembers read flags on the device so they survive an app restart.
///
/// Stored as `{id: isRead}` *overrides* rather than a plain "read ids" set,
/// because swipe-to-unread has to be remembered too. Only confirmed saves are
/// written here, never optimistic guesses, so a crash mid-save can't persist
/// a state the server never accepted.
class ReadStateLocalDataSource {
  const ReadStateLocalDataSource(this._prefs);

  static const String storageKey = 'notices.read_overrides.v1';

  final SharedPreferences _prefs;

  Map<String, bool> readOverrides() {
    final raw = _prefs.getString(storageKey);
    if (raw == null) return const {};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return decoded.map((id, value) => MapEntry(id, value == true));
    } on FormatException {
      // Corrupt storage shouldn't brick the list; the server copy still works.
      return const {};
    } on TypeError {
      return const {};
    }
  }

  Future<void> saveReadStates(Map<String, bool> changes) async {
    if (changes.isEmpty) return;
    final merged = {...readOverrides(), ...changes};
    await _prefs.setString(storageKey, jsonEncode(merged));
  }
}

@Riverpod(keepAlive: true)
ReadStateLocalDataSource readStateLocalDataSource(Ref ref) =>
    ReadStateLocalDataSource(ref.watch(sharedPreferencesProvider));
