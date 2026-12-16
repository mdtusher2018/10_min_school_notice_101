import 'package:notice_101/core/l10n/locale_keys.g.dart';
import 'package:notice_101/features/notices/domain/notice.dart';
import 'package:notice_101/features/notices/domain/notice_filter.dart';

/// Translation keys for the enums. A `switch` instead of `'filter.${f.name}'`,
/// so a typo can't compile and a new enum value without a label won't either.
extension NoticeFilterL10n on NoticeFilter {
  String get labelKey => switch (this) {
        NoticeFilter.all => LocaleKeys.filter_all,
        NoticeFilter.unread => LocaleKeys.filter_unread,
        NoticeFilter.exams => LocaleKeys.filter_exams,
        NoticeFilter.classes => LocaleKeys.filter_classes,
        NoticeFilter.general => LocaleKeys.filter_general,
      };
}

extension NoticeCategoryL10n on NoticeCategory {
  String get labelKey => switch (this) {
        NoticeCategory.exams => LocaleKeys.category_exams,
        NoticeCategory.classes => LocaleKeys.category_classes,
        NoticeCategory.general => LocaleKeys.category_general,
      };
}
