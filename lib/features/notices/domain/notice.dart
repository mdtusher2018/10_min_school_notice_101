import 'package:freezed_annotation/freezed_annotation.dart';

part 'notice.freezed.dart';

enum NoticeCategory {
  general,
  exams,
  classes;

  static NoticeCategory fromKey(String key) =>
      values.firstWhere((c) => c.name == key, orElse: () => general);
}

@freezed
abstract class Notice with _$Notice {
  const Notice._();

  const factory Notice({
    required String id,
    required NoticeCategory category,
    required String titleEn,
    required String titleBn,
    required String bodyEn,
    required String bodyBn,
    required DateTime publishedAt,
    required bool isRead,
    String? linkUrl,
  }) = _Notice;

  String title(String lang) => lang == 'bn' ? titleBn : titleEn;
  String body(String lang) => lang == 'bn' ? bodyBn : bodyEn;
}
