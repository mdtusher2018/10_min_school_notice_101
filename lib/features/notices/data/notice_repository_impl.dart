import 'package:dio/dio.dart';
import 'package:notice_101/features/notices/data/read_store.dart';
import 'package:notice_101/features/notices/domain/notice.dart';
import 'package:notice_101/features/notices/domain/notice_repository.dart';

class NoticeRepositoryImpl implements NoticeRepository {
  NoticeRepositoryImpl(this._dio, this._store);

  final Dio _dio;
  final ReadStore _store;
  Set<String> _knownIds = {};

  @override
  Future<List<Notice>> fetchNotices() async {
    try {
      final res = await _dio.get<Map<String, dynamic>>('/notices');
      final raw = (res.data!['notices'] as List).cast<Map<String, dynamic>>();
      final localRead = _store.load();
      final notices = [
        for (final j in raw) _toNotice(j, localRead.contains(j['id'])),
      ]..sort((a, b) => b.publishedAt.compareTo(a.publishedAt));
      _knownIds = {for (final n in notices) n.id};
      return notices;
    } on DioException catch (e) {
      throw NoticeException(e);
    }
  }

  @override
  Future<void> markRead(String id) async {
    try {
      await _dio.post<Map<String, dynamic>>('/notices/$id/read');
      // Persist only after the (mock) server accepted it.
      await _store.addAll([id]);
    } on DioException catch (e) {
      throw NoticeException(e);
    }
  }

  @override
  Future<void> markAllRead() async {
    try {
      await _dio.post<Map<String, dynamic>>('/notices/read-all');
      await _store.addAll(_knownIds);
    } on DioException catch (e) {
      throw NoticeException(e);
    }
  }

  Notice _toNotice(Map<String, dynamic> j, bool readLocally) => Notice(
        id: j['id'] as String,
        category: NoticeCategory.fromKey(j['category'] as String),
        titleEn: j['title_en'] as String,
        titleBn: j['title_bn'] as String,
        bodyEn: j['body_en'] as String,
        bodyBn: j['body_bn'] as String,
        publishedAt: DateTime.parse(j['published_at'] as String),
        isRead: (j['is_read'] as bool) || readLocally,
        linkUrl: j['link_url'] as String?,
      );
}
