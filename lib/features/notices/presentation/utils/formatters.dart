import 'package:easy_localization/easy_localization.dart';
import 'package:notice_101/core/l10n/locale_keys.g.dart';

const _bnDigits = ['০', '১', '২', '৩', '৪', '৫', '৬', '৭', '৮', '৯'];

String localizeDigits(String input, String lang) {
  if (lang != 'bn') return input;
  return input.replaceAllMapped(
    RegExp(r'[0-9]'),
    (m) => _bnDigits[int.parse(m[0]!)],
  );
}

String relativeTime(DateTime t, {required String lang, DateTime? now}) {
  final current = now ?? DateTime.now();
  final diff = current.difference(t);
  if (diff.inMinutes < 1) return LocaleKeys.time_justNow.tr();
  if (diff.inMinutes < 60) {
    return localizeDigits(
      LocaleKeys.time_minutesAgo.tr(args: ['${diff.inMinutes}']),
      lang,
    );
  }
  if (diff.inHours < 24) {
    return localizeDigits(
      LocaleKeys.time_hoursAgo.tr(args: ['${diff.inHours}']),
      lang,
    );
  }
  final days = DateTime(
    current.year,
    current.month,
    current.day,
  ).difference(DateTime(t.year, t.month, t.day)).inDays;
  if (days == 1) return LocaleKeys.time_yesterday.tr();
  return DateFormat('EEE', lang).format(t);
}
