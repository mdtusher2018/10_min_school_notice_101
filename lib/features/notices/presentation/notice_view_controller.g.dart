// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notice_view_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// UI-only state: which chip is selected and which card is expanded.

@ProviderFor(NoticeView)
final noticeViewProvider = NoticeViewProvider._();

/// UI-only state: which chip is selected and which card is expanded.
final class NoticeViewProvider
    extends $NotifierProvider<NoticeView, NoticeViewState> {
  /// UI-only state: which chip is selected and which card is expanded.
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

String _$noticeViewHash() => r'e212e31b023cdad401598e273267d7b8cca6963a';

/// UI-only state: which chip is selected and which card is expanded.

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
