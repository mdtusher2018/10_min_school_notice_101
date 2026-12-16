import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:notice_101/core/debug/debug_flags.dart';

/// Brief: list answers after 5 s (so the skeleton is visible), writes ~0.5 s.
const kListLatency = Duration(seconds: 5);
const kWriteLatency = Duration(milliseconds: 500);

/// A tiny in-memory server behind Dio, implementing the brief's contract:
///   GET  /notices[?filter=unread]
///   POST /notices/{id}/read
///   POST /notices/read-all
/// Read flags live in memory here; the repository also persists them locally.
class MockNoticesAdapter implements HttpClientAdapter {
  MockNoticesAdapter({
    required List<Map<String, dynamic>> seed,
    required Set<String> alreadyRead,
    required this.flags,
    DateTime Function()? clock,
  })  : _clock = clock ?? DateTime.now,
        _items = [
          for (final m in seed)
            {...m, 'is_read': m['is_read'] == true || alreadyRead.contains(m['id'])},
        ];

  final List<Map<String, dynamic>> _items;
  final DebugFlags flags;
  final DateTime Function() _clock;
  static final _readRoute = RegExp(r'^/notices/([^/]+)/read$');

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final isGet = options.method.toUpperCase() == 'GET';
    await Future<void>.delayed(isGet ? kListLatency : kWriteLatency);

    final shouldFail = isGet ? flags.takeLoadFailure() : flags.takeSaveFailure();
    if (shouldFail) return _json({'error': 'server_error'}, 500);

    final uri = options.uri;
    if (isGet && uri.path == '/notices') {
      final now = _clock();
      final onlyUnread = uri.queryParameters['filter'] == 'unread';
      final notices = flags.takeEmptyLoad()
          ? <Map<String, dynamic>>[]
          : [
              for (final m in _items)
                if (!onlyUnread || m['is_read'] == false) _publish(m, now),
            ];
      return _json({'server_time': now.toIso8601String(), 'notices': notices}, 200);
    }

    if (!isGet && uri.path == '/notices/read-all') {
      var updated = 0;
      for (final m in _items) {
        if (m['is_read'] == false) {
          m['is_read'] = true;
          updated++;
        }
      }
      return _json({'updated': updated}, 200);
    }

    final match = isGet ? null : _readRoute.firstMatch(uri.path);
    if (match != null) {
      final id = match.group(1);
      final item = _items.where((m) => m['id'] == id).firstOrNull;
      if (item == null) return _json({'error': 'not_found'}, 404);
      item['is_read'] = true;
      return _json({'id': id, 'is_read': true}, 200);
    }
    return _json({'error': 'not_found'}, 404);
  }

  /// The JSON stores `age_minutes` so relative times ("2 h ago") stay true
  /// whenever the app runs; the API turns it into an absolute `published_at`.
  Map<String, dynamic> _publish(Map<String, dynamic> m, DateTime now) {
    final out = Map<String, dynamic>.of(m);
    final age = out.remove('age_minutes') as int;
    out['published_at'] = now.subtract(Duration(minutes: age)).toIso8601String();
    return out;
  }

  ResponseBody _json(Object body, int status) => ResponseBody.fromString(
        jsonEncode(body),
        status,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );

  @override
  void close({bool force = false}) {}
}
