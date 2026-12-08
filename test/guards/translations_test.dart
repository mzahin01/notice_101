import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

Set<String> keysOf(String lang) {
  final json =
      jsonDecode(File('assets/translations/$lang.json').readAsStringSync())
          as Map<String, dynamic>;
  final keys = <String>{};
  void walk(Map<String, dynamic> node, String prefix) {
    for (final MapEntry(:key, :value) in node.entries) {
      final path = prefix.isEmpty ? key : '$prefix.$key';
      if (value is Map<String, dynamic>) {
        walk(value, path);
      } else {
        expect(value, isA<String>(), reason: path);
        expect((value as String).trim(), isNotEmpty, reason: path);
        keys.add(path);
      }
    }
  }

  walk(json, '');
  return keys;
}

void main() {
  test('en.json and bn.json have the same keys', () {
    final en = keysOf('en');
    final bn = keysOf('bn');
    expect(en.difference(bn), isEmpty, reason: 'missing in bn.json');
    expect(bn.difference(en), isEmpty, reason: 'missing in en.json');
  });

  test('every key used in lib/ exists', () {
    final en = keysOf('en');
    final used = <String>{};
    final pattern = RegExp(r"""tr\(\s*'([a-z_]+(?:\.[a-z_]+)+|[a-z_]+)'""");
    for (final file in Directory('lib').listSync(recursive: true)) {
      if (file is! File || !file.path.endsWith('.dart')) continue;
      for (final m in pattern.allMatches(file.readAsStringSync())) {
        used.add(m[1]!);
      }
    }
    expect(used, isNotEmpty);
    expect(used.difference(en), isEmpty);
  });
}
