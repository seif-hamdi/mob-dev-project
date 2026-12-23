import 'package:intl/intl.dart';

/// 845 seconds -> "14:05". Over an hour -> "1:02:03".
String clock(num seconds) {
  final s = seconds.floor();
  final h = s ~/ 3600, m = (s % 3600) ~/ 60, r = s % 60;
  String two(int n) => n.toString().padLeft(2, '0');
  return h > 0 ? '$h:${two(m)}:${two(r)}' : '${two(m)}:${two(r)}';
}

/// The real length: "13 s" under a minute, otherwise whole minutes ("42 min").
String minutes(int seconds) =>
    seconds < 60 ? '${seconds.clamp(0, 59)} s' : '${(seconds / 60).round()} min';

/// The big number and its unit for the meetings screen: (13, seconds) or (42, minutes).
(String, String) lengthParts(int seconds) =>
    seconds < 60 ? ('${seconds.clamp(0, 59)}', 'seconds') : ('${(seconds / 60).round()}', 'minutes');

/// "Mon 21 Dec"
String shortDate(DateTime d) => DateFormat('EEE d MMM').format(d);

/// "Mon 21 Dec 2026". With a language code the weekday and month are written
/// in that language (en, fr, ar, es, de, it); digits stay 0-9.
String longDate(DateTime d, {String? language}) {
  final names = _dateNames[language?.toLowerCase()];
  if (names == null) return DateFormat('EEE d MMM y').format(d);
  return '${names.$1[d.weekday - 1]} ${d.day} ${names.$2[d.month - 1]} ${d.year}';
}

/// (weekdays Monday first, months), short forms.
const _dateNames = <String, (List<String>, List<String>)>{
  'fr': (
    ['lun.', 'mar.', 'mer.', 'jeu.', 'ven.', 'sam.', 'dim.'],
    ['janv.', 'févr.', 'mars', 'avr.', 'mai', 'juin', 'juil.', 'août', 'sept.', 'oct.', 'nov.', 'déc.'],
  ),
  'ar': (
    ['الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت', 'الأحد'],
    ['يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو', 'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر'],
  ),
  'es': (
    ['lun', 'mar', 'mié', 'jue', 'vie', 'sáb', 'dom'],
    ['ene', 'feb', 'mar', 'abr', 'may', 'jun', 'jul', 'ago', 'sep', 'oct', 'nov', 'dic'],
  ),
  'de': (
    ['Mo.', 'Di.', 'Mi.', 'Do.', 'Fr.', 'Sa.', 'So.'],
    ['Jan.', 'Feb.', 'März', 'Apr.', 'Mai', 'Juni', 'Juli', 'Aug.', 'Sept.', 'Okt.', 'Nov.', 'Dez.'],
  ),
  'it': (
    ['lun', 'mar', 'mer', 'gio', 'ven', 'sab', 'dom'],
    ['gen', 'feb', 'mar', 'apr', 'mag', 'giu', 'lug', 'ago', 'set', 'ott', 'nov', 'dic'],
  ),
};

/// Section titles of the meetings list.
String weekGroup(DateTime d, DateTime now) {
  DateTime monday(DateTime x) {
    final day = DateTime(x.year, x.month, x.day);
    return day.subtract(Duration(days: day.weekday - 1));
  }

  final diff = monday(now).difference(monday(d)).inDays ~/ 7;
  if (diff <= 0) return 'This week';
  if (diff == 1) return 'Last week';
  return DateFormat('MMMM y').format(d);
}
