# notice_app — project guide

"Notice 101": a single-screen school notice board (see README.md for the brief,
decisions and how to run). Package name `notice_app`.

## Always use the project skill

Before adding or changing a screen, widget, provider/notifier, repository,
datasource, model, endpoint, or route, **invoke the `feature` skill**
(`/feature`) and follow it. Keep `.claude/skills/feature/SKILL.md` updated when
the architecture evolves.

## Hard rules (non-negotiable)

- **State is Riverpod only, never `setState`.** Providers use
  `riverpod_annotation` codegen (`@riverpod` / `@Riverpod(keepAlive: true)`),
  not hand-written `StateNotifierProvider`s. Widgets are `ConsumerWidget`s;
  `ref.watch` in `build`, `ref.read` in callbacks, never mutate during build.
- **Feature folders:** `lib/features/<name>/{data,domain,presentation}`.
  **Presentation never imports `data/`** (or `core/network`, `core/mock`).
  Domain declares repository interfaces + a throwing provider; the data impl
  is bound in `lib/app/app_dependencies.dart`.
- **Every endpoint lives in `ApiUrls`** (`lib/core/network/api_urls.dart`):
  `static const` for fixed paths, `static String fn(id)` for parameterised
  ones. Never inline a path in a datasource.
- **All HTTP goes through the shared `dioProvider`.** Datasources don't catch;
  repositories convert `DioException` → `NoticeFailure` (sealed) in one place.
- **No hard-coded user text:** every string is a key in
  `assets/translations/{en,bn}.json` read with `context.tr(...)` (so widgets
  rebuild on language change). Add keys to *both* files (a test enforces it).
- **Colours and spacing from the theme:** `context.colors`, `context.spacing`,
  `context.noticeColors`, `context.textStyles` (`core/theme/theme_context.dart`).
  Hex values only in `core/theme/app_colors.dart`.
- **Snackbars** via `AppSnackBar.show(...)`. Never show raw error text.
- Models/state are `freezed`; DTOs add `json_serializable`. Run
  `dart run build_runner build` after changing annotated files and commit the
  generated files.
- Write `///` doc comments that explain *why*.

## Before finishing

- `dart format lib test integration_test`, `flutter analyze` (must be clean),
  `flutter test`.
- Confirm no `setState` and no `presentation → data` import was introduced.
