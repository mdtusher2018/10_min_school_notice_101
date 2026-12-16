import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/core/debug/debug_controller.dart';
import 'package:notice_101/core/error/app_failure.dart';
import 'package:notice_101/features/notices/domain/notice.dart';
import 'package:notice_101/features/notices/domain/notice_repository.dart';
import 'package:notice_101/features/notices/notices_providers.dart';
import 'package:notice_101/features/notices/presentation/notices_controller.dart';
import 'package:notice_101/features/notices/presentation/notices_state.dart';

class _FakeRepo implements NoticeRepository {
  Completer<void>? saveGate;
  bool failSave = false;
  bool failLoad = false;
  Completer<void>? loadGate;
  int saveCalls = 0;

  Notice _n(String id, {required bool read}) => Notice(
        id: id,
        category: NoticeCategory.general,
        titleEn: id,
        titleBn: id,
        bodyEn: '',
        bodyBn: '',
        publishedAt: DateTime(2026),
        isRead: read,
      );

  @override
  Future<List<Notice>> fetchNotices() async {
    await loadGate?.future;
    if (failLoad) throw const NetworkFailure();
    return [_n('a', read: false), _n('b', read: false), _n('c', read: true)];
  }

  Future<void> _save() async {
    saveCalls++;
    await saveGate?.future;
    if (failSave) throw const ServerFailure();
  }

  @override
  Future<void> markRead(String id) => _save();

  @override
  Future<void> markUnread(String id) => _save();

  @override
  Future<void> markAllRead() => _save();
}

void main() {
  late _FakeRepo repo;
  late ProviderContainer container;
  NoticesController controller() => container.read(noticesControllerProvider.notifier);
  NoticesState state() => container.read(noticesControllerProvider);

  Future<void> settle() async {
    while (state() is NoticesLoading) {
      await Future<void>.delayed(Duration.zero);
    }
  }

  setUp(() async {
    repo = _FakeRepo();
    container = ProviderContainer(
      overrides: [noticeRepositoryProvider.overrideWithValue(repo)],
    );
    addTearDown(container.dispose);
    expect(state(), isA<NoticesLoading>()); // starts clean, fetch begins at once
    await settle();
  });

  test('loads notices on first use', () {
    expect(state(), isA<NoticesLoaded>());
    expect(container.read(unreadCountProvider), 2);
  });

  test('marks read optimistically, before the save finishes', () async {
    repo.saveGate = Completer<void>();
    final pending = controller().markRead('a');
    expect(container.read(unreadCountProvider), 1);
    repo.saveGate!.complete();
    expect(await pending, isTrue);
    expect(container.read(unreadCountProvider), 1);
  });

  test('rolls back and reports failure when the save fails', () async {
    repo.failSave = true;
    expect(await controller().markRead('a'), isFalse);
    expect(container.read(unreadCountProvider), 2);
  });

  test('mark unread works and rolls back on failure', () async {
    expect(await controller().markUnread('c'), isTrue);
    expect(container.read(unreadCountProvider), 3);
    repo.failSave = true;
    expect(await controller().markRead('c'), isFalse);
    expect(container.read(unreadCountProvider), 3);
  });

  test('ignores a second tap while the first save is in flight', () async {
    repo.saveGate = Completer<void>();
    final first = controller().markRead('a');
    await controller().markRead('a');
    repo.saveGate!.complete();
    await first;
    expect(repo.saveCalls, 1);
  });

  test('mark all read rolls back only on failure', () async {
    repo.failSave = true;
    expect(await controller().markAllRead(), isFalse);
    expect(container.read(unreadCountProvider), 2);
  });

  test('debug showLoading rebuilds clean: skeleton first, then data', () async {
    container.read(debugControllerProvider.notifier).showLoading();
    expect(state(), isA<NoticesLoading>()); // old list is gone, not kept
    await settle();
    expect(state(), isA<NoticesLoaded>());
  });

  test('debug showError rebuilds clean, then lands on the error state', () async {
    repo.failLoad = true;
    container.read(debugControllerProvider.notifier).showError();
    expect(state(), isA<NoticesLoading>());
    await settle();
    final failed = state();
    expect(failed, isA<NoticesFailed>());
    expect((failed as NoticesFailed).failure, isA<NetworkFailure>());
  });

  test('retry from the error state rebuilds clean and recovers', () async {
    repo.failLoad = true;
    container.read(debugControllerProvider.notifier).showError();
    await settle();
    repo.failLoad = false;
    controller().reload();
    expect(state(), isA<NoticesLoading>());
    await settle();
    expect(state(), isA<NoticesLoaded>());
  });

  test('a late answer from an old load is ignored', () async {
    final slow = Completer<void>();
    repo.loadGate = slow;
    container.read(debugControllerProvider.notifier).showLoading(); // load #2 starts
    await Future<void>.delayed(Duration.zero);
    repo.loadGate = null;
    container.read(debugControllerProvider.notifier).showLoading(); // load #3 supersedes it
    await settle();
    slow.complete(); // stale load #2 finishes now
    await Future<void>.delayed(Duration.zero);
    expect(state(), isA<NoticesLoaded>());
  });
}
