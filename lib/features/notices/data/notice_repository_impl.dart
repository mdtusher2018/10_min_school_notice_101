import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:notice_101/core/error/app_failure.dart';
import 'package:notice_101/core/network/api_endpoints.dart';
import 'package:notice_101/features/notices/data/read_store.dart';
import 'package:notice_101/features/notices/domain/notice.dart';
import 'package:notice_101/features/notices/domain/notice_repository.dart';

class NoticeRepositoryImpl implements NoticeRepository {
  NoticeRepositoryImpl(this._dio, this._store);

  final Dio _dio;
  final ReadStore _store;
  Set<String> _knownIds = {};
  Set<String> _readIds = {};

  @override
  Future<List<Notice>> fetchNotices() => guardFailures(() async {
        final res = await _dio.get<Map<String, dynamic>>(ApiEndpoints.notices);
        final raw = (res.data!['notices'] as List).cast<Map<String, dynamic>>();
        final local = _store.load();
        final notices = [for (final j in raw) _toNotice(j, local)]
          ..sort((a, b) => b.publishedAt.compareTo(a.publishedAt));
        _knownIds = {for (final n in notices) n.id};
        _readIds = {
          for (final n in notices)
            if (n.isRead) n.id,
        };
        return notices;
      });

  @override
  Future<void> markRead(String id) => guardFailures(() async {
        await _dio.post<Map<String, dynamic>>(ApiEndpoints.markRead(id));
        _readIds.add(id);
        await _persist();
      });

  @override
  Future<void> markUnread(String id) => guardFailures(() async {
        await _dio.post<Map<String, dynamic>>(ApiEndpoints.markUnread(id));
        _readIds.remove(id);
        await _persist();
      });

  @override
  Future<void> markAllRead() => guardFailures(() async {
        await _dio.post<Map<String, dynamic>>(ApiEndpoints.readAll);
        _readIds = {..._knownIds};
        await _persist();
      });

  /// Runs only after the server accepted the change. A storage hiccup must not
  /// undo a save that actually succeeded, so it is logged, not thrown.
  Future<void> _persist() async {
    try {
      await _store.save(_readIds);
    } catch (e) {
      debugPrint('Could not persist read state: $e');
    }
  }

  Notice _toNotice(Map<String, dynamic> j, Set<String>? local) {
    final id = j['id'] as String;
    return Notice(
      id: id,
      category: NoticeCategory.fromKey(j['category'] as String),
      titleEn: j['title_en'] as String,
      titleBn: j['title_bn'] as String,
      bodyEn: j['body_en'] as String,
      bodyBn: j['body_bn'] as String,
      publishedAt: DateTime.parse(j['published_at'] as String),
      // Local state wins once the user has changed anything.
      isRead: local == null ? (j['is_read'] as bool) : local.contains(id),
      linkUrl: j['link_url'] as String?,
    );
  }
}
