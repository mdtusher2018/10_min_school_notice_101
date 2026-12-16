import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:notice_101/core/debug/debug_flags.dart';
import 'package:notice_101/core/theme/app_theme.dart';
import 'package:notice_101/features/notices/domain/notice.dart';
import 'package:notice_101/features/notices/domain/notice_filter.dart';
import 'package:notice_101/features/notices/presentation/notice_view_controller.dart';
import 'package:notice_101/features/notices/presentation/notices_controller.dart';
import 'package:notice_101/features/notices/presentation/utils/formatters.dart';
import 'package:notice_101/features/notices/presentation/widgets/notice_card.dart';
import 'package:notice_101/features/notices/presentation/widgets/skeleton_list.dart';
import 'package:notice_101/features/notices/presentation/widgets/state_view.dart';

enum _Menu { language, failLoad, failSave, emptyLoad }

class NoticesScreen extends ConsumerWidget {
  const NoticesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(noticesControllerProvider);
    final view = ref.watch(noticeViewProvider);
    final unread = ref.watch(unreadCountProvider);
    final controller = ref.read(noticesControllerProvider.notifier);
    final lang = context.locale.languageCode;
    final sp = context.sp;
    final cs = context.colors;

    ref.listen<AsyncValue<List<Notice>>>(noticesControllerProvider, (_, next) {
      if (next.hasError && next.hasValue && !next.isLoading) {
        _snack(context, 'error.refreshFailed'.tr(), controller.refresh);
      }
    });

    final Widget body;
    var showFilters = false;
    if (async.hasValue) {
      final all = async.requireValue;
      showFilters = all.isNotEmpty;
      final items = [
        for (final n in all)
          // Keep the card you just opened visible even on the Unread filter.
          if (view.filter.matches(n) ||
              (view.filter == NoticeFilter.unread && n.id == view.expandedId))
            n,
      ];
      if (all.isEmpty) {
        body = _Centered(
          child: StateView(
            icon: Icons.campaign_outlined,
            title: 'empty.title'.tr(),
            subtitle: 'empty.subtitle'.tr(),
          ),
        );
      } else if (items.isEmpty) {
        final caughtUp = view.filter == NoticeFilter.unread;
        body = _Centered(
          child: StateView(
            icon: caughtUp ? Icons.check_circle_outline : Icons.inbox_outlined,
            title: (caughtUp ? 'caughtUp.title' : 'noneInCategory.title').tr(),
            subtitle: (caughtUp ? 'caughtUp.subtitle' : 'noneInCategory.subtitle').tr(),
          ),
        );
      } else {
        body = ListView.separated(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(sp.lg, sp.sm, sp.lg, sp.xl),
          itemCount: items.length,
          separatorBuilder: (_, __) => SizedBox(height: sp.md),
          itemBuilder: (context, i) {
            final n = items[i];
            return NoticeCard(
              key: ValueKey(n.id),
              notice: n,
              expanded: view.expandedId == n.id,
              onTap: () => _onTap(context, ref, n),
            );
          },
        );
      }
    } else if (async.isLoading) {
      body = const SkeletonList();
    } else {
      body = _Centered(
        child: StateView(
          icon: Icons.warning_amber_rounded,
          isError: true,
          title: 'error.title'.tr(),
          subtitle: 'error.subtitle'.tr(),
          actionLabel: 'error.retry'.tr(),
          onAction: () => ref.invalidate(noticesControllerProvider),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Text('notices.title'.tr(), style: const TextStyle(fontWeight: FontWeight.w700)),
            if (unread > 0) ...[
              SizedBox(width: sp.sm),
              Semantics(
                label: 'notices.unreadCount'.tr(args: ['$unread']),
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: sp.sm, vertical: sp.xs),
                  decoration: BoxDecoration(color: cs.primary, borderRadius: BorderRadius.circular(99)),
                  child: Text(
                    localizeDigits('$unread', lang),
                    style: TextStyle(color: cs.onPrimary, fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: unread == 0 ? null : () => _markAll(context, ref),
            child: Text('notices.markAllRead'.tr()),
          ),
          PopupMenuButton<_Menu>(
            onSelected: (m) => _onMenu(context, ref, m),
            itemBuilder: (_) => [
              PopupMenuItem(value: _Menu.language, child: Text('menu.language'.tr())),
              PopupMenuItem(value: _Menu.failLoad, child: Text('menu.failLoad'.tr())),
              PopupMenuItem(value: _Menu.failSave, child: Text('menu.failSave'.tr())),
              PopupMenuItem(value: _Menu.emptyLoad, child: Text('menu.emptyLoad'.tr())),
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
                        label: Text('filter.${f.name}'.tr()),
                        selected: view.filter == f,
                        onSelected: (_) => ref.read(noticeViewProvider.notifier).setFilter(f),
                      ),
                  ],
                ),
              ),
            ),
          Expanded(
            child: RefreshIndicator(onRefresh: controller.refresh, child: body),
          ),
        ],
      ),
    );
  }

  Future<void> _onTap(BuildContext context, WidgetRef ref, Notice n) async {
    final view = ref.read(noticeViewProvider.notifier);
    final wasExpanded = ref.read(noticeViewProvider).expandedId == n.id;
    view.toggle(n.id);
    if (wasExpanded || n.isRead) return;
    await _markRead(context, ref, n.id);
  }

  Future<void> _markRead(BuildContext context, WidgetRef ref, String id) async {
    final ok = await ref.read(noticesControllerProvider.notifier).markRead(id);
    if (!ok && context.mounted) {
      _snack(context, 'error.markFailed'.tr(), () => _markRead(context, ref, id));
    }
  }

  Future<void> _markAll(BuildContext context, WidgetRef ref) async {
    final ok = await ref.read(noticesControllerProvider.notifier).markAllRead();
    if (!ok && context.mounted) {
      _snack(context, 'error.markFailed'.tr(), () => _markAll(context, ref));
    }
  }

  void _onMenu(BuildContext context, WidgetRef ref, _Menu m) {
    final flags = ref.read(debugFlagsProvider);
    switch (m) {
      case _Menu.language:
        context.setLocale(
          context.locale.languageCode == 'en' ? const Locale('bn') : const Locale('en'),
        );
        return;
      case _Menu.failLoad:
        flags.failNextLoad = true;
      case _Menu.failSave:
        flags.failNextSave = true;
      case _Menu.emptyLoad:
        flags.emptyNextLoad = true;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('menu.armed'.tr())));
  }

  void _snack(BuildContext context, String message, VoidCallback onRetry) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          action: SnackBarAction(label: 'error.retry'.tr(), onPressed: onRetry),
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
