import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';

/// Answers "is there a network right now?".
typedef OnlineCheck = Future<bool> Function();

/// The real check. `connectivity_plus` returns a list of active transports;
/// the device is offline when that list says `none`.
Future<bool> deviceIsOnline() async {
  final results = await Connectivity().checkConnectivity();
  return results.isNotEmpty && !results.contains(ConnectivityResult.none);
}

/// Fails every request at once with a connection error when the device is
/// offline.
///
/// The mock API lives in memory, so it would happily answer without a
/// network. This makes "turn off the internet" behave like a real backend,
/// and fail fast instead of after the 5-second mock delay.
class ConnectivityInterceptor extends Interceptor {
  ConnectivityInterceptor(this._isOnline);

  final OnlineCheck _isOnline;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (await _isOnline()) {
      handler.next(options);
      return;
    }
    handler.reject(
      DioException.connectionError(
        requestOptions: options,
        reason: 'Device is offline',
      ),
    );
  }
}
