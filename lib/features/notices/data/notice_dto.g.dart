// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notice_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_NoticeDto _$NoticeDtoFromJson(Map<String, dynamic> json) => $checkedCreate(
  '_NoticeDto',
  json,
  ($checkedConvert) {
    final val = _NoticeDto(
      id: $checkedConvert('id', (v) => v as String),
      category: $checkedConvert('category', (v) => v as String?),
      titleEn: $checkedConvert('title_en', (v) => v as String),
      titleBn: $checkedConvert('title_bn', (v) => v as String),
      bodyEn: $checkedConvert('body_en', (v) => v as String),
      bodyBn: $checkedConvert('body_bn', (v) => v as String),
      publishedAt: $checkedConvert('published_at', (v) => v as String),
      isRead: $checkedConvert('is_read', (v) => v as bool),
      link: $checkedConvert('link', (v) => v as String?),
    );
    return val;
  },
  fieldKeyMap: const {
    'titleEn': 'title_en',
    'titleBn': 'title_bn',
    'bodyEn': 'body_en',
    'bodyBn': 'body_bn',
    'publishedAt': 'published_at',
    'isRead': 'is_read',
  },
);

Map<String, dynamic> _$NoticeDtoToJson(_NoticeDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'category': instance.category,
      'title_en': instance.titleEn,
      'title_bn': instance.titleBn,
      'body_en': instance.bodyEn,
      'body_bn': instance.bodyBn,
      'published_at': instance.publishedAt,
      'is_read': instance.isRead,
      'link': instance.link,
    };
