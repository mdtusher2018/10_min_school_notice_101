import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/core/error/app_failure.dart';

void main() {
  final ro = RequestOptions(path: '/x');

  test('maps Dio errors to failures', () {
    expect(
      AppFailure.from(DioException(requestOptions: ro, type: DioExceptionType.receiveTimeout)),
      isA<TimeoutFailure>(),
    );
    expect(
      AppFailure.from(DioException(requestOptions: ro, type: DioExceptionType.connectionError)),
      isA<NetworkFailure>(),
    );
    expect(
      AppFailure.from(DioException(
        requestOptions: ro,
        type: DioExceptionType.badResponse,
        response: Response(requestOptions: ro, statusCode: 500),
      )),
      isA<ServerFailure>(),
    );
  });

  test('any other error becomes UnknownFailure so rollback always happens', () {
    expect(AppFailure.from(StateError('bad json')), isA<UnknownFailure>());
  });

  test('guardFailures converts thrown errors', () {
    expect(guardFailures<void>(() async => throw StateError('x')), throwsA(isA<UnknownFailure>()));
  });
}
