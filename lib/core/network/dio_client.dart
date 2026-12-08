import 'package:dio/dio.dart';

import 'connectivity_interceptor.dart';

/// Builds the app's [Dio]. The [adapter] decides where requests go; in this
/// app it is always the in-memory mock API.
Dio createDio({
  required HttpClientAdapter adapter,
  required OnlineCheck isOnline,
}) {
  final dio = Dio(
    BaseOptions(
      baseUrl: 'https://mock.notice101.local',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
      responseType: ResponseType.json,
    ),
  );
  dio.httpClientAdapter = adapter;
  dio.interceptors.add(ConnectivityInterceptor(isOnline));
  return dio;
}
