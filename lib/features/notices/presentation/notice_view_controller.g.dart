// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notice_view_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// UI-only state: which chip is selected and which card is expanded.
/// Watches the debug epoch, so a reload or reset also clears the filter and
/// collapses any open card, with no manual reset code.

@ProviderFor(NoticeView)
final noticeViewProvider = NoticeViewProvider._();

/// UI-only state: which chip is selected and which card is expanded.
/// Watches the debug epoch, so a reload or reset also clears the filter and
/// collapses any open card, with no manual reset code.
final class NoticeViewProvider
    extends $NotifierProvider<NoticeView, NoticeViewState> {
  /// UI-only state: which chip is selected and which card is expanded.
  /// Watches the debug epoch, so a reload or reset also clears the filter and
  /// collapses any open card, with no manual reset code.
  NoticeViewProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticeViewProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticeViewHash();

  @$internal
  @override
  NoticeView create() => NoticeView();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NoticeViewState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NoticeViewState>(value),
    );
  }
}

String _$noticeViewHash() => r'e1686dd4d27c110b21e0a88c4dea810c9a8031c4';

/// UI-only state: which chip is selected and which card is expanded.
/// Watches the debug epoch, so a reload or reset also clears the filter and
/// collapses any open card, with no manual reset code.

abstract class _$NoticeView extends $Notifier<NoticeViewState> {
  NoticeViewState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<NoticeViewState, NoticeViewState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<NoticeViewState, NoticeViewState>,
              NoticeViewState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
