import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:notice_101/core/debug/debug_controller.dart';
import 'package:notice_101/features/notices/domain/notice_filter.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'notice_view_controller.freezed.dart';
part 'notice_view_controller.g.dart';

@freezed
abstract class NoticeViewState with _$NoticeViewState {
  const factory NoticeViewState({
    @Default(NoticeFilter.all) NoticeFilter filter,
    String? expandedId,
  }) = _NoticeViewState;
}

/// UI-only state: which chip is selected and which card is expanded.
/// Watches the debug epoch, so a reload or reset also clears the filter and
/// collapses any open card, with no manual reset code.
@Riverpod(keepAlive: true)
class NoticeView extends _$NoticeView {
  @override
  NoticeViewState build() {
    ref.watch(debugEpochProvider);
    return const NoticeViewState();
  }

  void setFilter(NoticeFilter filter) => state = state.copyWith(filter: filter);

  void toggle(String id) =>
      state = state.copyWith(expandedId: state.expandedId == id ? null : id);
}
