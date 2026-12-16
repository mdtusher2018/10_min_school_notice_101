import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:notice_101/app.dart';
import 'package:notice_101/core/debug/debug_flags.dart';
import 'package:notice_101/core/network/mock_notices_adapter.dart';
import 'package:notice_101/features/notices/data/notice_repository_impl.dart';
import 'package:notice_101/features/notices/data/read_store.dart';
import 'package:notice_101/features/notices/domain/notice_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Composition root: the only place that wires data-layer classes together.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();

  final store = ReadStore(await SharedPreferences.getInstance());
  final flags = DebugFlags();
  final json = jsonDecode(await rootBundle.loadString('assets/mock/notices.json'))
      as Map<String, dynamic>;

  final dio = Dio(BaseOptions(baseUrl: 'https://mock.notice101.local'))
    ..httpClientAdapter = MockNoticesAdapter(
      seed: (json['notices'] as List).cast<Map<String, dynamic>>(),
      alreadyRead: store.load(),
      flags: flags,
    );

  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('bn')],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      child: ProviderScope(
        overrides: [
          debugFlagsProvider.overrideWithValue(flags),
          noticeRepositoryProvider.overrideWithValue(NoticeRepositoryImpl(dio, store)),
        ],
        child: const App(),
      ),
    ),
  );
}
