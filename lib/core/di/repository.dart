
part of 'dependency.dart';


@Riverpod(keepAlive: true)
NoticeRepository noticeRepository(Ref ref) => NoticeRepositoryImpl(
      ref.watch(dioProvider),
      ReadStore(ref.watch(keyValueStoreProvider)),
    );
