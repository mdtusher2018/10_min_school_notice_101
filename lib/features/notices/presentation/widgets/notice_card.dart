import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_101/core/l10n/locale_keys.g.dart';
import 'package:notice_101/core/theme/app_theme.dart';
import 'package:notice_101/features/notices/domain/notice.dart';
import 'package:notice_101/features/notices/presentation/utils/formatters.dart';
import 'package:notice_101/features/notices/presentation/utils/l10n_labels.dart';

/// Unread is shown with more than colour: bold title, a "New" text pill with
/// a dot, a heavier border and full opacity. Read cards fade back.
class NoticeCard extends StatelessWidget {
  const NoticeCard({
    super.key,
    required this.notice,
    required this.expanded,
    required this.onTap,
  });

  final Notice notice;
  final bool expanded;
  final VoidCallback onTap;

  IconData get _icon => switch (notice.category) {
    NoticeCategory.exams => Icons.campaign_outlined,
    NoticeCategory.classes => Icons.videocam_outlined,
    NoticeCategory.general => Icons.description_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final lang = context.locale.languageCode;
    final cs = context.colors;
    final tt = Theme.of(context).textTheme;
    final sp = context.sp;
    final unread = !notice.isRead;
    final meta =
        '${relativeTime(notice.publishedAt, lang: lang)} · '
        '${notice.category.labelKey.tr()}';

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 200),
      opacity: unread || expanded ? 1 : 0.6,
      child: Card(
        margin: EdgeInsets.zero,
        elevation: 0,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(sp.lg),
          side: BorderSide(
            color: unread ? cs.primary : cs.outlineVariant,
            width: unread ? 1.5 : 1,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.all(sp.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: cs.primaryContainer,
                        borderRadius: BorderRadius.circular(sp.md),
                      ),
                      child: Icon(
                        _icon,
                        color: unread ? cs.primary : cs.onSurfaceVariant,
                      ),
                    ),
                    SizedBox(width: sp.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            notice.title(lang),
                            style: tt.titleMedium?.copyWith(
                              fontWeight: unread
                                  ? FontWeight.w700
                                  : FontWeight.w400,
                            ),
                          ),
                          SizedBox(height: sp.xs),
                          Text(
                            meta,
                            style: tt.bodySmall?.copyWith(
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (unread) _NewPill(label: LocaleKeys.notices_new.tr()),
                  ],
                ),
                AnimatedSize(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOut,
                  alignment: Alignment.topCenter,
                  child: expanded
                      ? Padding(
                          padding: EdgeInsets.only(top: sp.md),
                          child: SizedBox(
                            width: double.infinity,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(notice.body(lang), style: tt.bodyMedium),
                                if (notice.linkUrl != null) ...[
                                  SizedBox(height: sp.sm),
                                  Chip(
                                    avatar: const Icon(
                                      Icons.attach_file,
                                      size: 18,
                                    ),
                                    label: Text(
                                      LocaleKeys.notices_attachment.tr(),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        )
                      : const SizedBox(width: double.infinity),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NewPill extends StatelessWidget {
  const _NewPill({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    final cs = context.colors;
    final sp = context.sp;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: sp.sm, vertical: sp.xs),
      decoration: BoxDecoration(
        color: cs.primaryContainer,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: cs.primary,
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(width: sp.xs),
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: cs.onPrimaryContainer,
            ),
          ),
        ],
      ),
    );
  }
}
