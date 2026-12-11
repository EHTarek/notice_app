import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_app/app/notice_app.dart';
import 'package:notice_app/core/l10n/app_locales.dart';
import 'package:notice_app/core/storage/shared_preferences_provider.dart';
import 'package:notice_app/features/notices/domain/failures/notice_failure.dart';
import 'package:notice_app/features/notices/domain/repositories/notices_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/fake_notices_repository.dart';

void main() {
  late FakeNoticesRepository repository;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    EasyLocalization.logger.enableBuildModes = [];
    await EasyLocalization.ensureInitialized();
  });

  setUp(() {
    repository = FakeNoticesRepository([
      buildNotice('a', age: const Duration(minutes: 10)),
      buildNotice('b', isRead: true, age: const Duration(hours: 3)),
    ]);
  });

  Future<void> pumpApp(WidgetTester tester) async {
    final prefs = await SharedPreferences.getInstance();
    await tester.runAsync(() async {
      await tester.pumpWidget(
        EasyLocalization(
          supportedLocales: AppLocales.supported,
          path: AppLocales.path,
          fallbackLocale: AppLocales.english,
          startLocale: AppLocales.english,
          saveLocale: false,
          useOnlyLangCode: true,
          child: ProviderScope(
            retry: (_, _) => null,
            overrides: [
              sharedPreferencesProvider.overrideWithValue(prefs),
              noticesRepositoryProvider.overrideWithValue(repository),
            ],
            child: const NoticeApp(),
          ),
        ),
      );
      // Let easy_localization read the translation asset.
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pumpAndSettle();
  }

  testWidgets('tapping an unread notice opens it and counts the badge down', (
    tester,
  ) async {
    await pumpApp(tester);

    expect(find.text('Title a'), findsOneWidget);
    expect(find.text('New'), findsOneWidget);
    expect(find.text('1'), findsOneWidget); // unread badge
    expect(find.text('Body a'), findsNothing);

    await tester.tap(find.text('Title a'));
    await tester.pumpAndSettle();

    expect(find.text('Body a'), findsOneWidget); // opened in place
    expect(find.text('New'), findsNothing);
    expect(find.text('1'), findsNothing); // badge hidden at zero
  });

  testWidgets('a failed save rolls back and offers Retry', (tester) async {
    repository.failSaves = true;
    await pumpApp(tester);

    await tester.tap(find.text('Title a'));
    await tester.pumpAndSettle();

    expect(find.text("Couldn't mark as read"), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('New'), findsOneWidget); // unread again

    repository.failSaves = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('New'), findsNothing);
  });

  testWidgets('Unread filter shows "all caught up" after Mark all read', (
    tester,
  ) async {
    await pumpApp(tester);

    await tester.tap(find.text('Unread'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mark all read'));
    await tester.pumpAndSettle();

    expect(find.text("You're all caught up"), findsOneWidget);
  });

  testWidgets('first load failure shows the error view with Retry', (
    tester,
  ) async {
    repository.fetchFailure = const NoticeOfflineFailure();
    await pumpApp(tester);

    expect(find.text("Couldn't load notices"), findsOneWidget);

    repository.fetchFailure = null;
    await tester.tap(find.widgetWithText(FilledButton, 'Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Title a'), findsOneWidget);
  });

  testWidgets('no notices shows the empty view', (tester) async {
    repository.notices = [];
    await pumpApp(tester);
    expect(find.text('No notices yet'), findsOneWidget);
  });
}
