import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/features/notices/data/notice_dto.dart';
import 'package:notice_101/features/notices/domain/notice.dart';

void main() {
  Map<String, dynamic> raw({String? category = 'exams', String? link}) => {
    'id': 'n_x',
    'category': category,
    'title_en': 'T',
    'title_bn': 'শি',
    'body_en': 'B',
    'body_bn': 'বি',
    'published_at': '16:00:01',
    'is_read': false,
    'link': ?link,
  };

  test('the mock JSON parses into 12 notices, 6 unread', () {
    final json =
        jsonDecode(File('assets/mock/notices.json').readAsStringSync())
            as Map<String, dynamic>;
    final notices = [
      for (final item in json['notices'] as List<dynamic>)
        NoticeDto.fromJson(item as Map<String, dynamic>).toDomain(),
    ];
    expect(notices, hasLength(12));
    expect(notices.where((n) => !n.isRead), hasLength(6));
    expect(notices.map((n) => n.id).toSet(), hasLength(12));
    expect(notices.where((n) => n.link != null), hasLength(2));
    for (final n in notices) {
      expect(n.titleBn, isNotEmpty);
      expect(n.bodyBn, isNotEmpty);
    }
  });

  test('a missing link is null', () {
    expect(NoticeDto.fromJson(raw()).toDomain().link, isNull);
    expect(
      NoticeDto.fromJson(raw(link: 'https://example.com')).toDomain().link,
      'https://example.com',
    );
  });

  test('an unknown or missing category shows as General', () {
    expect(
      NoticeDto.fromJson(raw(category: 'sports')).toDomain().category,
      NoticeCategory.general,
    );
    expect(
      NoticeDto.fromJson(raw(category: null)).toDomain().category,
      NoticeCategory.general,
    );
    expect(
      NoticeDto.fromJson(raw(category: 'Exams')).toDomain().category,
      NoticeCategory.exams,
    );
  });

  test('published_at is a time of day', () {
    expect(parseTimeOfDay('16:00:01'), const Duration(hours: 16, seconds: 1));
    expect(parseTimeOfDay('09:45'), const Duration(hours: 9, minutes: 45));
    expect(() => parseTimeOfDay('25:00:00'), throwsFormatException);
    expect(() => parseTimeOfDay('noon'), throwsFormatException);
  });
}
