import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../mock/mock_notice_server.dart';
import 'api_urls.dart';
import 'connectivity_checker.dart';
import 'connectivity_interceptor.dart';

part 'dio_provider.g.dart';

/// The single [Dio] client.
///
/// Its transport is swapped for [MockNoticeServer], so the rest of the stack
/// (interceptors, status codes, JSON decoding, `DioException`s) runs exactly
/// as it would against a real backend. Moving to a real API means deleting
/// one line here.
@Riverpod(keepAlive: true)
Dio dio(Ref ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: ApiUrls.baseUrl,
      connectTimeout: const Duration(seconds: 10),
      // Longer than the mock's 5 s load delay so the skeleton is never cut short.
      receiveTimeout: const Duration(seconds: 15),
      responseType: ResponseType.json,
    ),
  );
  dio.interceptors.add(
    ConnectivityInterceptor(ref.watch(connectivityCheckerProvider)),
  );
  dio.httpClientAdapter = ref.watch(mockNoticeServerProvider);
  ref.onDispose(dio.close);
  return dio;
}
