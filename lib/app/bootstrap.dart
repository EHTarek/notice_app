import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/l10n/app_locales.dart';
import 'app_dependencies.dart';
import 'notice_app.dart';

/// Async setup that has to finish before the first frame.
///
/// Shared by `main()` and the integration test that records the demo, so
/// both start the app exactly the same way.
Future<SharedPreferences> initializeApp() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  // Loads month/weekday names for Bangla as well as English ("সোম", "Mon").
  await initializeDateFormatting();
  return SharedPreferences.getInstance();
}

/// Creates the app's provider container.
///
/// Riverpod 3 retries failed providers automatically. That would hide the
/// error state the brief asks for (and quietly retry a failed load), so
/// retry is off: failures show once and the student decides to retry.
ProviderContainer createAppContainer(
  SharedPreferences preferences, {
  List<Override> extraOverrides = const [],
}) {
  return ProviderContainer(
    retry: (_, _) => null,
    overrides: [...appDependencies(preferences), ...extraOverrides],
  );
}

/// The root widget: localization around the provider scope around the app.
class NoticeAppRoot extends StatelessWidget {
  const NoticeAppRoot({super.key, required this.container});

  final ProviderContainer container;

  @override
  Widget build(BuildContext context) {
    return EasyLocalization(
      supportedLocales: AppLocales.supported,
      path: AppLocales.path,
      fallbackLocale: AppLocales.english,
      useOnlyLangCode: true,
      child: UncontrolledProviderScope(
        container: container,
        child: const NoticeApp(),
      ),
    );
  }
}
