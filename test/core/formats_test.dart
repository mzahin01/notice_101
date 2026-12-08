import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/core/l10n/formats.dart';

/// Looks keys up in the real translation file, so the test checks the words
/// people will see.
Translate translator(String lang) {
  final map =
      jsonDecode(File('assets/translations/$lang.json').readAsStringSync())
          as Map<String, dynamic>;
  return (key) {
    Object? node = map;
    for (final part in key.split('.')) {
      node = (node as Map<String, dynamic>)[part];
    }
    return node! as String;
  };
}

void main() {
  const times = {
    '11:59:59': Duration(hours: 11, minutes: 59, seconds: 59),
    '12:00:00': Duration(hours: 12),
    '16:00:01': Duration(hours: 16, seconds: 1),
  };

  String en(Duration t) => formatTimeOfDay(t, 'en', translator('en'));
  String bn(Duration t) => formatTimeOfDay(t, 'bn', translator('bn'));

  test('English uses a 12-hour clock with AM and PM', () {
    expect(en(times['11:59:59']!), '11:59 AM');
    expect(en(times['12:00:00']!), '12:00 PM');
    expect(en(times['16:00:01']!), '4:00 PM');
    expect(en(Duration.zero), '12:00 AM');
  });

  test('Bangla names the part of the day and uses Bangla digits', () {
    expect(bn(times['11:59:59']!), 'সকাল ১১:৫৯');
    expect(bn(times['12:00:00']!), 'দুপুর ১২:০০');
    expect(bn(times['16:00:01']!), 'বিকাল ৪:০০');
    expect(bn(const Duration(hours: 5, minutes: 40)), 'ভোর ৫:৪০');
    expect(bn(const Duration(hours: 19)), 'সন্ধ্যা ৭:০০');
    expect(bn(const Duration(hours: 21)), 'রাত ৯:০০');
    expect(bn(const Duration(hours: 2)), 'রাত ২:০০');
  });

  test('numbers use the language digits', () {
    expect(localizeNumber(12, 'en'), '12');
    expect(localizeNumber(12, 'bn'), '১২');
    expect(localizeNumber(6, 'bn'), '৬');
  });
}
