import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:notice_101/core/config/app_config.dart';
import 'package:notice_101/core/debug/mock_notices_adapter.dart';

/// The app's single Dio. Interceptors (auth, logging) belong here.
/// With `USE_MOCK_API=false` the mock adapter is simply never attached.
final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: AppConfig.baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
      headers: {'Accept': 'application/json'},
    ),
  );
  if (AppConfig.useMockApi) {
    dio.httpClientAdapter = ref.watch(mockNoticesAdapterProvider);
  }
  return dio;
});
