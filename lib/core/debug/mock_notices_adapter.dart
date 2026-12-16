import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:notice_101/core/debug/debug_controller.dart';
import 'package:notice_101/core/network/api_endpoints.dart';

/// Brief: list answers after 5 s (so the skeleton is visible), writes ~0.5 s.
const kListLatency = Duration(seconds: 5);
const kWriteLatency = Duration(milliseconds: 500);

/// A tiny in-memory server behind Dio. It only exists for demos and tests:
/// `AppConfig.useMockApi` decides whether Dio uses it. Read flags live in
/// memory here; the app's repository persists them locally.
class MockNoticesAdapter implements HttpClientAdapter {
  MockNoticesAdapter({
    required this.debug,
    DateTime Function()? clock,
    this.assetPath = 'assets/mock/notices.json',
  }) : _clock = clock ?? DateTime.now;

  final DebugController debug;
  final String assetPath;
  final DateTime Function() _clock;
  List<Map<String, dynamic>>? _items;
  int _seenVersion = 0;

  Future<List<Map<String, dynamic>>> _load() async {
    // A debug reset bumps the version: start again from the pristine seed.
    if (_seenVersion != debug.dataVersion) {
      _seenVersion = debug.dataVersion;
      _items = null;
    }
    final cached = _items;
    if (cached != null) return cached;
    final raw = jsonDecode(
      await rootBundle.loadString(assetPath),
    ) as Map<String, dynamic>;
    return _items = [
      for (final m in (raw['notices'] as List).cast<Map<String, dynamic>>())
        Map<String, dynamic>.of(m),
    ];
  }

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final isGet = options.method.toUpperCase() == 'GET';
    // One-shot switches are consumed up front, so the outcome of this request is
    // decided deterministically and never leaks into a later one.
    final scenario = isGet
        ? debug.takeLoadScenario()
        : (debug.takeSaveFailure() ? LoadScenario.fail : LoadScenario.normal);
    await Future<void>.delayed(isGet ? kListLatency : kWriteLatency);

    if (scenario == LoadScenario.fail) {
      return _json({'error': 'server_error'}, 500);
    }

    final items = await _load();
    final uri = options.uri;
    final path = uri.path;

    if (isGet && path == ApiEndpoints.notices) {
      final now = _clock();
      final onlyUnread = uri.queryParameters['filter'] == 'unread';
      final notices = scenario == LoadScenario.empty
          ? <Map<String, dynamic>>[]
          : [
              for (final m in items)
                if (!onlyUnread || m['is_read'] == false) _publish(m, now),
            ];
      return _json({
        'server_time': now.toIso8601String(),
        'notices': notices,
      }, 200);
    }

    if (!isGet && path == ApiEndpoints.readAll) {
      var updated = 0;
      for (final m in items) {
        if (m['is_read'] == false) {
          m['is_read'] = true;
          updated++;
        }
      }
      return _json({'updated': updated}, 200);
    }

    final match = isGet ? null : ApiEndpoints.noticeAction.firstMatch(path);
    if (match != null) {
      final id = match.group(1);
      final isRead = match.group(2) == 'read';
      final item = items.where((m) => m['id'] == id).firstOrNull;
      if (item == null) return _json({'error': 'not_found'}, 404);
      item['is_read'] = isRead;
      return _json({'id': id, 'is_read': isRead}, 200);
    }
    return _json({'error': 'not_found'}, 404);
  }

  /// The JSON stores `age_minutes` so relative times stay true whenever the
  /// app runs; the API turns it into an absolute `published_at`.
  Map<String, dynamic> _publish(Map<String, dynamic> m, DateTime now) {
    final out = Map<String, dynamic>.of(m);
    final age = out.remove('age_minutes') as int;
    out['published_at'] = now
        .subtract(Duration(minutes: age))
        .toIso8601String();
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

final mockNoticesAdapterProvider = Provider<MockNoticesAdapter>(
  (ref) =>
      MockNoticesAdapter(debug: ref.read(debugControllerProvider.notifier)),
);
