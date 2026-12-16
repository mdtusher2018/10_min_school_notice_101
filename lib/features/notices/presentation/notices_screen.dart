import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:notice_101/core/debug/debug_controller.dart';
import 'package:notice_101/core/l10n/locale_keys.g.dart';
import 'package:notice_101/core/theme/app_theme.dart';
import 'package:notice_101/features/notices/domain/notice.dart';
import 'package:notice_101/features/notices/domain/notice_filter.dart';
import 'package:notice_101/features/notices/presentation/notice_view_controller.dart';
import 'package:notice_101/features/notices/presentation/notices_controller.dart';
import 'package:notice_101/features/notices/presentation/notices_state.dart';
import 'package:notice_101/features/notices/presentation/utils/formatters.dart';
import 'package:notice_101/features/notices/presentation/utils/l10n_labels.dart';
import 'package:notice_101/features/notices/presentation/widgets/notice_card.dart';
import 'package:notice_101/features/notices/presentation/widgets/skeleton_list.dart';
import 'package:notice_101/features/notices/presentation/widgets/state_view.dart';

enum _Menu { language, reload, failLoad, emptyLoad, failSave, reset }

class NoticesScreen extends ConsumerWidget {
  const NoticesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(noticesControllerProvider);
    final view = ref.watch(noticeViewProvider);
    final unread = ref.watch(unreadCountProvider);
    final controller = ref.read(noticesControllerProvider.notifier);
    final lang = context.locale.languageCode;
    final sp = context.sp;
    final cs = context.colors;

    final Widget body = switch (state) {
      NoticesLoading() => const SkeletonList(),
      NoticesFailed(:final failure) => _Centered(
        child: StateView(
          icon: Icons.warning_amber_rounded,
          isError: true,
          title: LocaleKeys.error_title.tr(),
          subtitle: failure.subtitleKey.tr(),
          actionLabel: LocaleKeys.error_retry.tr(),
          onAction: controller.reload,
        ),
      ),
      NoticesLoaded(:final notices) => _loaded(context, ref, notices, view),
    };
    final showFilters = state is NoticesLoaded && state.notices.isNotEmpty;
    final hasNotices = state is NoticesLoaded && state.notices.isNotEmpty;
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Text(
              LocaleKeys.notices_title.tr(),
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            if (unread > 0) ...[
              SizedBox(width: sp.sm),
              Semantics(
                label: LocaleKeys.notices_unreadCount.tr(args: ['$unread']),
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: sp.sm,
                    vertical: sp.xs,
                  ),
                  decoration: BoxDecoration(
                    color: cs.primary,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    localizeDigits('$unread', lang),
                    style: TextStyle(
                      color: cs.onPrimary,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
        actions: [
          if (hasNotices)
            TextButton(
              onPressed: unread == 0 ? null : () => _markAll(context, ref),
              child: Text(LocaleKeys.notices_markAllRead.tr()),
            ),
          PopupMenuButton<_Menu>(
            onSelected: (m) => unawaited(_onMenu(context, ref, m)),
            itemBuilder: (_) => [
              PopupMenuItem(
                value: _Menu.language,
                child: Text(LocaleKeys.menu_language.tr()),
              ),
              PopupMenuItem(
                value: _Menu.reload,
                child: Text(LocaleKeys.menu_reload.tr()),
              ),
              PopupMenuItem(
                value: _Menu.failLoad,
                child: Text(LocaleKeys.menu_failLoad.tr()),
              ),
              PopupMenuItem(
                value: _Menu.emptyLoad,
                child: Text(LocaleKeys.menu_emptyLoad.tr()),
              ),
              PopupMenuItem(
                value: _Menu.failSave,
                child: Text(LocaleKeys.menu_failSave.tr()),
              ),
              PopupMenuItem(
                value: _Menu.reset,
                child: Text(LocaleKeys.menu_reset.tr()),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          if (showFilters)
            Padding(
              padding: EdgeInsets.fromLTRB(sp.lg, 0, sp.lg, sp.sm),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Wrap(
                  spacing: sp.sm,
                  runSpacing: sp.xs,
                  children: [
                    for (final f in NoticeFilter.values)
                      ChoiceChip(
                        label: Text(f.labelKey.tr()),
                        selected: view.filter == f,
                        onSelected: (_) =>
                            ref.read(noticeViewProvider.notifier).setFilter(f),
                      ),
                  ],
                ),
              ),
            ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                final ok = await controller.refresh();
                if (!ok && context.mounted) {
                  _snack(
                    context,
                    LocaleKeys.error_refreshFailed.tr(),
                    () => unawaited(controller.refresh()),
                  );
                }
              },
              child: body,
            ),
          ),
        ],
      ),
    );
  }

  Widget _loaded(
    BuildContext context,
    WidgetRef ref,
    List<Notice> all,
    NoticeViewState view,
  ) {
    final sp = context.sp;
    if (all.isEmpty) {
      return _Centered(
        child: StateView(
          icon: Icons.campaign_outlined,
          title: LocaleKeys.empty_title.tr(),
          subtitle: LocaleKeys.empty_subtitle.tr(),
        ),
      );
    }
    final items = [
      for (final n in all)
        // Keep the card you just opened visible even on the Unread filter.
        if (view.filter.matches(n) ||
            (view.filter == NoticeFilter.unread && n.id == view.expandedId))
          n,
    ];
    if (items.isEmpty) {
      final caughtUp = view.filter == NoticeFilter.unread;
      return _Centered(
        child: StateView(
          icon: caughtUp ? Icons.check_circle_outline : Icons.inbox_outlined,
          title:
              (caughtUp
                      ? LocaleKeys.caughtUp_title
                      : LocaleKeys.noneInCategory_title)
                  .tr(),
          subtitle:
              (caughtUp
                      ? LocaleKeys.caughtUp_subtitle
                      : LocaleKeys.noneInCategory_subtitle)
                  .tr(),
        ),
      );
    }
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(sp.lg, sp.sm, sp.lg, sp.xl),
      itemCount: items.length,
      separatorBuilder: (_, __) => SizedBox(height: sp.md),
      itemBuilder: (context, i) {
        final n = items[i];
        return Dismissible(
          key: ValueKey('swipe_${n.id}'),
          // The card never leaves: swiping only toggles read/unread.
          confirmDismiss: (_) async {
            unawaited(
              _setRead(context, ref, n.id, read: !n.isRead, offerUndo: true),
            );
            return false;
          },
          background: _SwipeBackground(
            alignment: AlignmentDirectional.centerStart,
            isRead: n.isRead,
          ),
          secondaryBackground: _SwipeBackground(
            alignment: AlignmentDirectional.centerEnd,
            isRead: n.isRead,
          ),
          child: NoticeCard(
            key: ValueKey(n.id),
            notice: n,
            expanded: view.expandedId == n.id,
            onTap: () => _onTap(context, ref, n),
          ),
        );
      },
    );
  }

  Future<void> _onTap(BuildContext context, WidgetRef ref, Notice n) async {
    final view = ref.read(noticeViewProvider.notifier);
    final wasExpanded = ref.read(noticeViewProvider).expandedId == n.id;
    view.toggle(n.id);
    if (wasExpanded || n.isRead) return;
    await _setRead(context, ref, n.id, read: true);
  }

  /// Shared by tap (mark read) and swipe (toggle). Failure rolls back inside the
  /// controller; here we only tell the user, with Retry. Swipes also get Undo.
  Future<void> _setRead(
    BuildContext context,
    WidgetRef ref,
    String id, {
    required bool read,
    bool offerUndo = false,
  }) async {
    final ok = await ref
        .read(noticesControllerProvider.notifier)
        .setRead(id, read);
    if (!context.mounted) return;
    if (!ok) {
      _snack(
        context,
        (read ? LocaleKeys.error_markFailed : LocaleKeys.error_markUnreadFailed)
            .tr(),
        () => unawaited(
          _setRead(context, ref, id, read: read, offerUndo: offerUndo),
        ),
      );
    } else if (offerUndo) {
      _snack(
        context,
        (read ? LocaleKeys.notices_markedRead : LocaleKeys.notices_markedUnread)
            .tr(),
        () => unawaited(_setRead(context, ref, id, read: !read)),
        actionLabel: LocaleKeys.notices_undo.tr(),
      );
    }
  }

  Future<void> _markAll(BuildContext context, WidgetRef ref) async {
    final ok = await ref.read(noticesControllerProvider.notifier).markAllRead();
    if (!ok && context.mounted) {
      _snack(
        context,
        LocaleKeys.error_markFailed.tr(),
        () => unawaited(_markAll(context, ref)),
      );
    }
  }

  Future<void> _onMenu(BuildContext context, WidgetRef ref, _Menu m) async {
    final debug = ref.read(debugControllerProvider.notifier);
    switch (m) {
      case _Menu.language:
        unawaited(
          context.setLocale(
            context.locale.languageCode == 'en'
                ? const Locale('bn')
                : const Locale('en'),
          ),
        );
      // The three reloads change debug state; the providers watching it rebuild
      // clean and fetch right away: skeleton for 5 s, then data / error / empty.
      case _Menu.reload:
        debug.showLoading();
      case _Menu.failLoad:
        debug.showError();
      case _Menu.emptyLoad:
        debug.showEmpty();
      case _Menu.failSave:
        debug.failNextSave();
        _info(context, LocaleKeys.menu_saveArmed.tr());
      case _Menu.reset:
        await debug.resetDemoData();
        if (context.mounted) _info(context, LocaleKeys.menu_resetDone.tr());
    }
  }

  void _info(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _snack(
    BuildContext context,
    String message,
    VoidCallback onAction, {
    String? actionLabel,
  }) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          action: SnackBarAction(
            label: actionLabel ?? LocaleKeys.error_retry.tr(),
            onPressed: onAction,
          ),
        ),
      );
  }
}

class _SwipeBackground extends StatelessWidget {
  const _SwipeBackground({required this.alignment, required this.isRead});
  final AlignmentGeometry alignment;
  final bool isRead;

  @override
  Widget build(BuildContext context) {
    final cs = context.colors;
    final sp = context.sp;
    return Container(
      alignment: alignment,
      padding: EdgeInsets.symmetric(horizontal: sp.xl),
      decoration: BoxDecoration(
        color: cs.primaryContainer,
        borderRadius: BorderRadius.circular(sp.lg),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isRead
                ? Icons.mark_email_unread_outlined
                : Icons.mark_email_read_outlined,
            color: cs.onPrimaryContainer,
          ),
          SizedBox(width: sp.sm),
          Text(
            (isRead
                    ? LocaleKeys.notices_swipeUnread
                    : LocaleKeys.notices_swipeRead)
                .tr(),
            style: TextStyle(
              color: cs.onPrimaryContainer,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// Centers a state view while staying scrollable, so pull-to-refresh works.
class _Centered extends StatelessWidget {
  const _Centered({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: box.maxHeight),
        child: Center(child: child),
      ),
    ),
  );
}
