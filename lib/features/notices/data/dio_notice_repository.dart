import 'dart:io';

import 'package:dio/dio.dart';
import 'package:json_annotation/json_annotation.dart';

import '../domain/notice.dart';
import '../domain/notice_failure.dart';
import '../domain/notice_repository.dart';
import 'notice_dto.dart';

/// [NoticeRepository] over HTTP. Turns every failure into a [NoticeFailure].
class DioNoticeRepository implements NoticeRepository {
  DioNoticeRepository(this._dio);

  final Dio _dio;

  @override
  Future<List<Notice>> fetchNotices({bool unreadOnly = false}) =>
      _guard(() async {
        final response = await _dio.get<Map<String, dynamic>>(
          '/notices',
          queryParameters: unreadOnly ? {'filter': 'unread'} : null,
        );
        final items = response.data!['notices'] as List<dynamic>;
        return [
          for (final item in items)
            NoticeDto.fromJson(item as Map<String, dynamic>).toDomain(),
        ];
      });

  @override
  Future<void> markRead(String id) =>
      _guard(() => _dio.post<void>('/notices/$id/read'));

  @override
  Future<void> markUnread(String id) =>
      _guard(() => _dio.post<void>('/notices/$id/unread'));

  @override
  Future<int> markAllRead() => _guard(() async {
    final response = await _dio.post<Map<String, dynamic>>('/notices/read-all');
    return response.data!['updated'] as int;
  });

  Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on DioException catch (e) {
      throw failureFromDio(e);
    } on FormatException {
      throw const UnexpectedFailure();
    } on TypeError {
      throw const UnexpectedFailure();
    } on CheckedFromJsonException {
      throw const UnexpectedFailure();
    }
  }
}

/// Maps a [DioException] to the failure the screen knows how to word.
NoticeFailure failureFromDio(DioException e) => switch (e.type) {
  DioExceptionType.connectionError ||
  DioExceptionType.connectionTimeout ||
  DioExceptionType.sendTimeout ||
  DioExceptionType.receiveTimeout => const OfflineFailure(),
  DioExceptionType.badResponse => ServerFailure(e.response?.statusCode),
  DioExceptionType.unknown when e.error is SocketException =>
    const OfflineFailure(),
  _ => const UnexpectedFailure(),
};
