import 'package:flutter/widgets.dart';

/// The languages the app ships with. `en` is the fallback for any missing key.
abstract final class AppLocales {
  static const Locale english = Locale('en');
  static const Locale bangla = Locale('bn');
  static const List<Locale> supported = [english, bangla];
  static const String path = 'assets/translations';
}
