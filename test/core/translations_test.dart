import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Every key must exist in both languages, so switching to Bangla can never
/// surface a raw key like `states.error_title` to a student.
void main() {
  Set<String> keysOf(String path, [String prefix = '']) {
    Set<String> walk(Map<String, dynamic> map, String prefix) => {
      for (final MapEntry(:key, :value) in map.entries)
        ...value is Map<String, dynamic>
            ? walk(value, '$prefix$key.')
            : {'$prefix$key'},
    };
    final json = jsonDecode(File(path).readAsStringSync());
    return walk(json as Map<String, dynamic>, prefix);
  }

  test('English and Bangla translations have the same keys', () {
    final en = keysOf('assets/translations/en.json');
    final bn = keysOf('assets/translations/bn.json');
    expect(en.difference(bn), isEmpty, reason: 'missing in bn.json');
    expect(bn.difference(en), isEmpty, reason: 'missing in en.json');
  });

  test('every translation key used in lib/ exists', () {
    final en = keysOf('assets/translations/en.json');
    final used = <String>{};
    final pattern = RegExp(r"""tr\(\s*'([a-z_]+\.[a-z_.]+)'""");
    for (final file in Directory('lib').listSync(recursive: true)) {
      if (file is! File || !file.path.endsWith('.dart')) continue;
      used.addAll(
        pattern.allMatches(file.readAsStringSync()).map((m) => m.group(1)!),
      );
    }
    expect(used, isNotEmpty);
    expect(used.difference(en), isEmpty);
  });
}
