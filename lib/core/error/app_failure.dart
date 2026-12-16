import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:notice_101/core/l10n/locale_keys.g.dart';

/// The single failure type the rest of the app sees. Data layers translate
/// anything that can go wrong (Dio, parsing, storage) into one of these, so
/// features only decide *what to do* (roll back, show a snackbar, show retry).
sealed class AppFailure implements Exception {
  const AppFailure([this.cause]);
  final Object? cause;

  factory AppFailure.from(Object error) {
    if (error is AppFailure) return error;
    if (error is DioException) {
      return switch (error.type) {
        DioExceptionType.connectionTimeout ||
        DioExceptionType.sendTimeout ||
        DioExceptionType.receiveTimeout =>
          TimeoutFailure(error),
        DioExceptionType.connectionError => NetworkFailure(error),
        DioExceptionType.badResponse => _fromStatus(error),
        _ => UnknownFailure(error),
      };
    }
    return UnknownFailure(error);
  }

  static AppFailure _fromStatus(DioException e) {
    final code = e.response?.statusCode ?? 0;
    if (code == 404) return NotFoundFailure(e);
    if (code >= 500) return ServerFailure(e);
    return UnknownFailure(e);
  }

  /// Translation key for the friendly sentence shown under an error title.
  String get subtitleKey => switch (this) {
        NetworkFailure() || TimeoutFailure() => LocaleKeys.error_subtitle,
        _ => LocaleKeys.error_subtitleGeneric,
      };
}

final class NetworkFailure extends AppFailure {
  const NetworkFailure([super.cause]);
}

final class TimeoutFailure extends AppFailure {
  const TimeoutFailure([super.cause]);
}

final class ServerFailure extends AppFailure {
  const ServerFailure([super.cause]);
}

final class NotFoundFailure extends AppFailure {
  const NotFoundFailure([super.cause]);
}

final class UnknownFailure extends AppFailure {
  const UnknownFailure([super.cause]);
}

/// Wrap every repository call: whatever is thrown (even a parsing TypeError)
/// becomes an [AppFailure], so optimistic updates can always roll back.
Future<T> guardFailures<T>(Future<T> Function() run) async {
  try {
    return await run();
  } catch (e, s) {
    debugPrint('Failure: $e\n$s');
    throw AppFailure.from(e);
  }
}
