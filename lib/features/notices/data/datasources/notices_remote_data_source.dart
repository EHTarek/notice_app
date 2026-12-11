import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/network/api_urls.dart';
import '../../../../core/network/dio_provider.dart';
import '../models/notice_dto.dart';

part 'notices_remote_data_source.g.dart';

/// One method per endpoint, no error handling: `DioException`s bubble up to
/// the repository, which is the single place that turns them into domain
/// failures.
class NoticesRemoteDataSource {
  const NoticesRemoteDataSource(this._dio);

  final Dio _dio;

  Future<NoticesResponseDto> fetchNotices({bool unreadOnly = false}) async {
    final response = await _dio.get<Map<String, dynamic>>(
      ApiUrls.notices,
      queryParameters: unreadOnly ? const {'filter': 'unread'} : null,
    );
    return NoticesResponseDto.fromJson(response.data!);
  }

  Future<void> markRead(String id) =>
      _dio.post<Map<String, dynamic>>(ApiUrls.markRead(id));

  Future<void> markUnread(String id) =>
      _dio.post<Map<String, dynamic>>(ApiUrls.markUnread(id));

  /// Returns how many notices the server changed.
  Future<int> markAllRead() async {
    final response = await _dio.post<Map<String, dynamic>>(ApiUrls.markAllRead);
    return (response.data?['updated'] as num?)?.toInt() ?? 0;
  }
}

@Riverpod(keepAlive: true)
NoticesRemoteDataSource noticesRemoteDataSource(Ref ref) =>
    NoticesRemoteDataSource(ref.watch(dioProvider));
