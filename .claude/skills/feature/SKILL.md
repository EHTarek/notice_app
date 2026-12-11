---
name: feature
description: Conventions and layered architecture for the notice_app (Notice 101) Flutter app. Use whenever adding or changing a screen, widget, provider/notifier, repository, datasource, model/DTO, endpoint, translation, or route in this project — so new code matches the existing structure. State is always Riverpod codegen, never setState.
---

# Working in notice_app

Stack: Flutter 3.47 / Dart 3.13, flutter_riverpod 3 + riverpod_annotation
codegen, go_router, dio, freezed 4 + json_serializable, easy_localization,
shared_preferences. Copy the shape of `features/notices` for anything new.

## Layout

```
lib/
  app/        bootstrap.dart (init + root widget), app_router.dart (go_router),
              app_dependencies.dart (binds domain interfaces → data impls)
  core/       theme/ network/ mock/ debug/ l10n/ settings/ storage/ widgets/
  features/<name>/
    domain/        entities (freezed), failures (sealed), repository interface
                   + throwing @Riverpod provider
    data/          models (freezed+json DTOs with toDomain()), datasources,
                   repository impl + its provider
    presentation/  controllers/ (notifiers, derived providers, UI actions),
                   state/ (freezed), screens/, widgets/
```

**Dependency rule:** presentation → domain ← data. Presentation never imports
`data/`, `core/network` or `core/mock`.

## Adding something — checklist

1. **Endpoint** → `ApiUrls` (`core/network/api_urls.dart`). If it's mocked,
   add the route to `MockNoticeServer.fetch` (`core/mock/`).
2. **DTO** → `data/models/`, `@freezed` + `fromJson`, `@JsonKey(name:)` for
   snake_case, `toDomain()` mapper.
3. **Datasource method** → one per endpoint, uses the injected `Dio`, no
   try/catch.
4. **Repository** → interface in `domain/repositories/`, impl in
   `data/repositories/`. Wrap calls in `_guard` so every failure is a
   `NoticeFailure` subtype. Persist only *confirmed* changes locally.
5. **Bind** the impl in `lib/app/app_dependencies.dart` if it's a new interface.
6. **Notifier** → `presentation/controllers/`, `@riverpod class X extends _$X`.
   - Async lists: `Future<State> build()`.
   - Optimistic changes: flip state, record the in-flight save in state (the
     double-tap guard), call the repo, then settle or roll back *only* what
     this call changed. Check `ref.mounted` after awaits.
   - Return an outcome enum; let the UI decide on snackbars.
7. **Derived values** → small `@riverpod` functions (`ref.watch(x.select(...))`).
8. **UI actions needing `BuildContext`** (snackbars, launching URLs) → a
   plain class holding `WidgetRef` + `BuildContext` (see `NoticeActions`).
9. **Widgets** → `ConsumerWidget`; compute per-item values in `build` and pass
   them down instead of `ref.watch` inside item builders.
10. **Text** → keys in `assets/translations/en.json` **and** `bn.json`, read
    with `context.tr('key')`. Numbers via `context.localizedNumber`, times via
    `context.relativeTime`.
11. **Styling** → `context.colors / spacing / noticeColors / textStyles`. New
    tokens go in `AppSpacing` / `NoticeColors` / `AppPalette`, never inline.
12. **Routes** → `GoRoute` in `app_router.dart`, name in `AppRoutes`.
13. Run `dart run build_runner build`, `dart format`, `flutter analyze`,
    `flutter test`. Add a test for any new controller logic with
    `ProviderContainer.test(retry: (_, _) => null, overrides: [...])`.

## Gotchas

- Riverpod 3 auto-retries failed providers. The app disables this
  (`retry: (_, _) => null`) so error states show; do the same in tests.
- `AsyncValue.value` is nullable (the old `valueOrNull`); `requireValue` throws.
- `Override` is imported from `package:flutter_riverpod/misc.dart`.
- The skeleton animates forever: in widget tests make loads instant (fake
  repo) or `pumpAndSettle` will time out.
- Debug failure switches (`core/debug`) are one-shot and only reachable from
  the ⋮ menu in debug builds.
