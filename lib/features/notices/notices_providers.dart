import 'package:notice_101/core/network/dio_provider.dart';
import 'package:notice_101/core/storage/key_value_store.dart';
import 'package:notice_101/features/notices/data/notice_repository_impl.dart';
import 'package:notice_101/features/notices/data/read_store.dart';
import 'package:notice_101/features/notices/domain/notice_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'notices_providers.g.dart';

/// The feature's own wiring (its "DI file"). Presentation reads the interface
/// from here and never imports `data/` directly. Adding a feature means adding
/// one of these files, not editing `main.dart`.
@Riverpod(keepAlive: true)
NoticeRepository noticeRepository(Ref ref) => NoticeRepositoryImpl(
      ref.watch(dioProvider),
      ReadStore(ref.watch(keyValueStoreProvider)),
    );
