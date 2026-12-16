import 'package:notice_101/features/notices/domain/notice.dart';

enum NoticeFilter {
  all,
  unread,
  exams,
  classes,
  general;

  bool matches(Notice n) => switch (this) {
        NoticeFilter.all => true,
        NoticeFilter.unread => !n.isRead,
        NoticeFilter.exams => n.category == NoticeCategory.exams,
        NoticeFilter.classes => n.category == NoticeCategory.classes,
        NoticeFilter.general => n.category == NoticeCategory.general,
      };
}
