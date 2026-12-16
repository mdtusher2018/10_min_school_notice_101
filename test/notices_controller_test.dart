import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/features/notices/domain/notice.dart';
import 'package:notice_101/features/notices/domain/notice_repository.dart';
import 'package:notice_101/features/notices/presentation/notices_controller.dart';

class _FakeRepo implements NoticeRepository {
  Completer<void>? saveGate;
  bool failSave = false;
  int saveCalls = 0;

  @override
  Future<List<Notice>> fetchNotices() async => [
        for (final id in ['a', 'b'])
          Notice(
            id: id,
            category: NoticeCategory.general,
            titleEn: id,
            titleBn: id,
            bodyEn: '',
            bodyBn: '',
            publishedAt: DateTime(2026),
            isRead: false,
          ),
      ];

  @override
  Future<void> markRead(String id) async {
    saveCalls++;
    await saveGate?.future;
    if (failSave) throw const NoticeException();
  }

  @override
  Future<void> markAllRead() async {
    if (failSave) throw const NoticeException();
  }
}

void main() {
  late _FakeRepo repo;
  late ProviderContainer container;

  setUp(() async {
    repo = _FakeRepo();
    container = ProviderContainer(
      overrides: [noticeRepositoryProvider.overrideWithValue(repo)],
    );
    addTearDown(container.dispose);
    await container.read(noticesControllerProvider.future);
  });

  test('marks read optimistically, before the save finishes', () async {
    repo.saveGate = Completer<void>();
    final pending = container.read(noticesControllerProvider.notifier).markRead('a');
    expect(container.read(unreadCountProvider), 1);
    repo.saveGate!.complete();
    expect(await pending, isTrue);
    expect(container.read(unreadCountProvider), 1);
  });

  test('rolls back and reports failure when the save fails', () async {
    repo.failSave = true;
    final ok = await container.read(noticesControllerProvider.notifier).markRead('a');
    expect(ok, isFalse);
    expect(container.read(unreadCountProvider), 2);
  });

  test('ignores a second tap while the first save is in flight', () async {
    repo.saveGate = Completer<void>();
    final c = container.read(noticesControllerProvider.notifier);
    final first = c.markRead('a');
    await c.markRead('a');
    repo.saveGate!.complete();
    await first;
    expect(repo.saveCalls, 1);
  });

  test('mark all read rolls back only on failure', () async {
    repo.failSave = true;
    final ok = await container.read(noticesControllerProvider.notifier).markAllRead();
    expect(ok, isFalse);
    expect(container.read(unreadCountProvider), 2);
  });
}
