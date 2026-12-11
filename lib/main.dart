import 'package:flutter/widgets.dart';

import 'app/bootstrap.dart';

Future<void> main() async {
  final preferences = await initializeApp();
  runApp(NoticeAppRoot(container: createAppContainer(preferences)));
}
