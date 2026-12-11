import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/services.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'connectivity_checker.g.dart';

/// Answers "is the device on a network right now?".
///
/// The API is mocked, so without this check turning on airplane mode would
/// change nothing. The brief asks for the error state to show when the
/// connection is off, so every request asks this first.
class ConnectivityChecker {
  ConnectivityChecker([Connectivity? connectivity])
    : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;

  Future<bool> isOnline() async {
    try {
      final results = await _connectivity.checkConnectivity();
      return results.any((r) => r != ConnectivityResult.none);
    } on PlatformException {
      // If the platform can't tell us, assume online rather than block the
      // user behind a false "offline" error.
      return true;
    } on MissingPluginException {
      return true;
    }
  }
}

@Riverpod(keepAlive: true)
ConnectivityChecker connectivityChecker(Ref ref) => ConnectivityChecker();
