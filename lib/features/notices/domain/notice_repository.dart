import 'package:notice_101/features/notices/domain/notice.dart';

/// All methods throw `AppFailure` (never raw Dio/parsing errors).
abstract interface class NoticeRepository {
  Future<List<Notice>> fetchNotices();
  Future<void> markRead(String id);
  Future<void> markUnread(String id);
  Future<void> markAllRead();
}
