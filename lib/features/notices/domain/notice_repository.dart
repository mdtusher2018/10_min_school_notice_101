import 'package:notice_101/features/notices/domain/notice.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'notice_repository.g.dart';

/// Thrown for any failed load or save. Carries no raw server text, so the UI
/// can only ever show friendly, localized copy.
class NoticeException implements Exception {
  const NoticeException([this.cause]);
  final Object? cause;
}

abstract interface class NoticeRepository {
  Future<List<Notice>> fetchNotices();
  Future<void> markRead(String id);
  Future<void> markAllRead();
}

/// Presentation depends on this interface only. The concrete implementation is
/// injected in `main.dart`, so screens never import the data layer.
@Riverpod(keepAlive: true)
NoticeRepository noticeRepository(Ref ref) =>
    throw UnimplementedError('noticeRepositoryProvider must be overridden');
