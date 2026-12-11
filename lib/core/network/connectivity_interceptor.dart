import 'package:dio/dio.dart';

import 'connectivity_checker.dart';

/// Fails a request early with a `connectionError` when the device is offline,
/// exactly like a real HTTP call would, so the repository maps it to the same
/// "offline" failure it would get in production.
class ConnectivityInterceptor extends Interceptor {
  ConnectivityInterceptor(this._checker);

  final ConnectivityChecker _checker;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (await _checker.isOnline()) {
      handler.next(options);
      return;
    }
    handler.reject(
      DioException(
        requestOptions: options,
        type: DioExceptionType.connectionError,
        message: 'Device is offline',
      ),
    );
  }
}
