import 'package:intl/intl.dart';

/// الأرقام دائماً غربية (لاتينية) في كل اللغات — حتى العربية.
/// نستخدم locale 'fr' للتنسيق ثم نستبدل اسم الشهر بالعربية عند الحاجة.
const _westernLocale = 'fr';

String formatDate(String? iso, [String locale = 'fr']) {
  if (iso == null || iso.isEmpty) return '—';
  final d = DateTime.tryParse(iso)?.toLocal();
  if (d == null) return '—';
  // نستخدم fr دائماً للأرقام الغربية، ثم نستبدل اسم الشهر بالعربية إن طُلب ذلك
  final formatted = DateFormat('d MMM y', _westernLocale).format(d);
  if (locale != 'ar') return formatted;
  const monthsFr = [
    'janv.',
    'févr.',
    'mars',
    'avr.',
    'mai',
    'juin',
    'juil.',
    'août',
    'sept.',
    'oct.',
    'nov.',
    'déc.'
  ];
  const monthsAr = [
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر'
  ];
  var result = formatted;
  for (var i = 0; i < monthsFr.length; i++) {
    result = result.replaceAll(monthsFr[i], monthsAr[i]);
  }
  return result;
}

String formatMoney(num amount) =>
    '${NumberFormat('#,###', _westernLocale).format(amount)} DA';

/// تحويل أي أرقام عربية-هندية إلى غربية.
String westernize(String s) => s
    .replaceAll('٠', '0')
    .replaceAll('١', '1')
    .replaceAll('٢', '2')
    .replaceAll('٣', '3')
    .replaceAll('٤', '4')
    .replaceAll('٥', '5')
    .replaceAll('٦', '6')
    .replaceAll('٧', '7')
    .replaceAll('٨', '8')
    .replaceAll('٩', '9');

int daysRemaining(String? endIso) {
  final end = DateTime.tryParse(endIso ?? '');
  if (end == null) return 0;
  return (end.difference(DateTime.now()).inHours / 24).ceil();
}

String initials(String first, String last) {
  String c(String s) => s.isEmpty ? '' : s[0].toUpperCase();
  return '${c(first)}${c(last)}';
}
