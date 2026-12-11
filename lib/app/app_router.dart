import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../features/notices/presentation/screens/notices_screen.dart';

part 'app_router.g.dart';

/// Route names, so navigation never depends on raw path strings.
abstract final class AppRoutes {
  static const String notices = 'notices';
}

/// One route today. go_router is here so deep links (e.g. a push
/// notification opening a notice) have somewhere to land later.
@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        name: AppRoutes.notices,
        builder: (context, state) => const NoticesScreen(),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
}
