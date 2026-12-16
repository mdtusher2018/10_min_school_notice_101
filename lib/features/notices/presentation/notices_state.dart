import 'package:notice_101/core/error/app_failure.dart';
import 'package:notice_101/features/notices/domain/notice.dart';

/// The list screen is always in exactly one of these. A plain state machine
/// (not AsyncValue), so "loading" can never be confused with a stale list.
sealed class NoticesState {
  const NoticesState();
}

final class NoticesLoading extends NoticesState {
  const NoticesLoading();
}

final class NoticesLoaded extends NoticesState {
  const NoticesLoaded(this.notices);
  final List<Notice> notices;
}

final class NoticesFailed extends NoticesState {
  const NoticesFailed(this.failure);
  final AppFailure failure;
}
