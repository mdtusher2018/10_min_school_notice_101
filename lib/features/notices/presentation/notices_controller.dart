import 'package:notice_101/features/notices/domain/notice.dart';
import 'package:notice_101/features/notices/domain/notice_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'notices_controller.g.dart';

@Riverpod(keepAlive: true)
class NoticesController extends _$NoticesController {
  final _inFlight = <String>{};
  bool _markingAll = false;

  @override
  Future<List<Notice>> build() => ref.watch(noticeRepositoryProvider).fetchNotices();

  /// Pull to refresh / retry. Keeps the previous list on screen while loading.
  Future<void> refresh() async {
    ref.invalidateSelf();
    try {
      await future;
    } catch (_) {
      // The error is exposed through `state`; nothing to rethrow here.
    }
  }

  /// Optimistic. Returns false only when the save failed (and was rolled back).
  Future<bool> markRead(String id) async {
    final list = state.value;
    if (list == null || _inFlight.contains(id)) return true; // double-tap guard
    final target = list.where((n) => n.id == id).firstOrNull;
    if (target == null || target.isRead) return true;

    _inFlight.add(id);
    _setRead({id}, true);
    try {
      await ref.read(noticeRepositoryProvider).markRead(id);
      return true;
    } on NoticeException {
      _setRead({id}, false); // rollback
      return false;
    } finally {
      _inFlight.remove(id);
    }
  }

  Future<bool> markAllRead() async {
    final list = state.value;
    if (list == null || _markingAll) return true; // double-tap guard
    final ids = {
      for (final n in list)
        if (!n.isRead) n.id,
    };
    if (ids.isEmpty) return true;

    _markingAll = true;
    _setRead(ids, true);
    try {
      await ref.read(noticeRepositoryProvider).markAllRead();
      return true;
    } on NoticeException {
      _setRead(ids, false); // rollback only what we changed
      return false;
    } finally {
      _markingAll = false;
    }
  }

  void _setRead(Set<String> ids, bool value) {
    final list = state.value;
    if (list == null) return;
    state = AsyncData([
      for (final n in list) ids.contains(n.id) ? n.copyWith(isRead: value) : n,
    ]);
  }
}

@riverpod
int unreadCount(Ref ref) =>
    ref.watch(noticesControllerProvider).value?.where((n) => !n.isRead).length ?? 0;
