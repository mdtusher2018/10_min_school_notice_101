import 'dart:async';

import 'package:notice_101/core/debug/debug_controller.dart';
import 'package:notice_101/core/di/dependency.dart';
import 'package:notice_101/core/error/app_failure.dart';
import 'package:notice_101/features/notices/domain/notice_repository.dart';
import 'package:notice_101/features/notices/presentation/notices_state.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'notices_controller.g.dart';

@Riverpod(keepAlive: true)
class NoticesController extends _$NoticesController {
  final _inFlight = <String>{};
  bool _markingAll = false;
  int _generation = 0;

  /// Runs on first use and again whenever a watched provider changes or the
  /// provider is invalidated. Every run starts from a clean `NoticesLoading`
  /// and fetches immediately; nothing from the previous run survives.
  @override
  NoticesState build() {
    final repo = ref.watch(noticeRepositoryProvider);
    ref.watch(debugEpochProvider); // debug reload => clean rebuild + fetch now

    _inFlight.clear();
    _markingAll = false;
    final generation = ++_generation;
    ref.onDispose(
      () => _generation++,
    ); // late answers from old runs are ignored

    // Microtask: providers must not modify other providers while building.
    Future.microtask(() => _load(generation, repo));
    return const NoticesLoading();
  }

  Future<void> _load(int generation, NoticeRepository repo) async {
    try {
      final notices = await repo.fetchNotices();
      if (generation == _generation) state = NoticesLoaded(notices);
    } on AppFailure catch (failure) {
      if (generation == _generation) state = NoticesFailed(failure);
    }
  }

  /// Retry from the error screen: rebuild clean (skeleton, then data or error).
  void reload() => ref.invalidateSelf();

  /// Pull to refresh. A loaded list stays on screen while refreshing and stays
  /// if the refresh fails; returns false so the screen can say so kindly.
  Future<bool> refresh() async {
    if (state is! NoticesLoaded) {
      reload();
      return true;
    }
    final generation = _generation;
    try {
      final notices = await ref.read(noticeRepositoryProvider).fetchNotices();
      if (generation == _generation) state = NoticesLoaded(notices);
      return true;
    } on AppFailure {
      return generation != _generation; // a stale failure isn't worth reporting
    }
  }

  Future<bool> markRead(String id) => setRead(id, true);
  Future<bool> markUnread(String id) => setRead(id, false);

  /// Optimistic. Returns false only when the save failed (and was rolled back).
  Future<bool> setRead(String id, bool read) async {
    final current = state;
    if (current is! NoticesLoaded || _inFlight.contains(id)) {
      return true; // double-tap guard
    }
    final target = current.notices.where((n) => n.id == id).firstOrNull;
    if (target == null || target.isRead == read) return true;

    final generation = _generation;
    _inFlight.add(id);
    _apply({id}, read);
    try {
      final repo = ref.read(noticeRepositoryProvider);
      await (read ? repo.markRead(id) : repo.markUnread(id));
      return true;
    } on AppFailure {
      if (generation != _generation) {
        return true; // state was rebuilt; nothing to undo
      }
      _apply({id}, !read); // rollback
      return false;
    } finally {
      _inFlight.remove(id);
    }
  }

  Future<bool> markAllRead() async {
    final current = state;
    if (current is! NoticesLoaded || _markingAll) {
      return true; // double-tap guard
    }
    final ids = {
      for (final n in current.notices)
        if (!n.isRead) n.id,
    };
    if (ids.isEmpty) return true;

    final generation = _generation;
    _markingAll = true;
    _apply(ids, true);
    try {
      await ref.read(noticeRepositoryProvider).markAllRead();
      return true;
    } on AppFailure {
      if (generation != _generation) return true;
      _apply(ids, false); // rollback only what we changed
      return false;
    } finally {
      _markingAll = false;
    }
  }

  void _apply(Set<String> ids, bool read) {
    final current = state;
    if (current is! NoticesLoaded) return;
    state = NoticesLoaded([
      for (final n in current.notices)
        ids.contains(n.id) ? n.copyWith(isRead: read) : n,
    ]);
  }
}

@riverpod
int unreadCount(Ref ref) {
  final state = ref.watch(noticesControllerProvider);
  return state is NoticesLoaded
      ? state.notices.where((n) => !n.isRead).length
      : 0;
}
