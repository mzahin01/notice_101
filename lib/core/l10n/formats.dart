/// Locale-aware digits and times.
///
/// Pure functions with the translation lookup passed in, so they can be unit
/// tested without a widget tree.
library;

typedef Translate = String Function(String key);

const _banglaDigits = ['০', '১', '২', '৩', '৪', '৫', '৬', '৭', '৮', '৯'];

bool _isBangla(String languageCode) => languageCode == 'bn';

/// [text] with ASCII digits written in the language's own digits.
String localizeDigits(String text, String languageCode) {
  if (!_isBangla(languageCode)) return text;
  return text.replaceAllMapped(
    RegExp('[0-9]'),
    (m) => _banglaDigits[int.parse(m[0]!)],
  );
}

/// [value] in the language's digits, for counts such as the unread badge.
String localizeNumber(int value, String languageCode) =>
    localizeDigits('$value', languageCode);

/// A time of day, given as the time since midnight.
///
/// English: "5:30 PM". Bangla: "বিকাল ৫:৩০", naming the part of the day the
/// way people say it. The words come from the translation files.
String formatTimeOfDay(
  Duration sinceMidnight,
  String languageCode,
  Translate translate,
) {
  final hour = sinceMidnight.inHours % 24;
  final minute = sinceMidnight.inMinutes % 60;
  final hour12 = hour % 12 == 0 ? 12 : hour % 12;
  final clock = '$hour12:${minute.toString().padLeft(2, '0')}';

  if (_isBangla(languageCode)) {
    final part = translate('time.${_dayPart(hour)}');
    return '$part ${localizeDigits(clock, languageCode)}';
  }
  return '$clock ${translate(hour < 12 ? 'time.am' : 'time.pm')}';
}

String _dayPart(int hour) => switch (hour) {
  >= 4 && < 6 => 'dawn',
  >= 6 && < 12 => 'morning',
  >= 12 && < 15 => 'noon',
  >= 15 && < 18 => 'afternoon',
  >= 18 && < 20 => 'evening',
  _ => 'night',
};
