import 'package:flutter/material.dart';

import '../core/theme/colors.dart';

/// تقويم بسيط يستخدم الأرقام الغربية (لاتينية) دائماً والأشهر بالعربية.
/// لا يعتمد على تنسيق Flutter للغة العربية الذي يُنتج أرقاماً هندية.
class WesternCalendar extends StatefulWidget {
  final DateTime initialDate;
  final DateTime firstDate;
  final DateTime lastDate;
  final ValueChanged<DateTime> onDateChanged;
  final Set<int>? highlightWeekdays; // أيام بالأحد=7... نستخدم weekday من Dart
  final bool rtl;

  const WesternCalendar({
    super.key,
    required this.initialDate,
    required this.firstDate,
    required this.lastDate,
    required this.onDateChanged,
    this.highlightWeekdays,
    this.rtl = true,
  });

  @override
  State<WesternCalendar> createState() => _WesternCalendarState();
}

class _WesternCalendarState extends State<WesternCalendar> {
  late DateTime _month;
  late DateTime _selected;

  static const _monthsAr = [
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
    'ديسمبر',
  ];
  static const _monthsEn = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];
  static const _weekdaysArShort = [
    'إثن',
    'ثلا',
    'أرب',
    'خمي',
    'جمع',
    'سبت',
    'أحد'
  ];
  static const _weekdaysEnShort = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun'
  ];

  @override
  void initState() {
    super.initState();
    _selected = _dateOnly(widget.initialDate);
    _month = DateTime(_selected.year, _selected.month, 1);
  }

  DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  void _select(DateTime d) {
    if (d.isBefore(widget.firstDate) || d.isAfter(widget.lastDate)) return;
    setState(() => _selected = d);
    widget.onDateChanged(d);
  }

  void _prevMonth() => setState(() {
        _month = DateTime(_month.year, _month.month - 1, 1);
      });

  void _nextMonth() => setState(() {
        _month = DateTime(_month.year, _month.month + 1, 1);
      });

  @override
  Widget build(BuildContext context) {
    final months = widget.rtl ? _monthsAr : _monthsEn;
    final weekdays = widget.rtl ? _weekdaysArShort : _weekdaysEnShort;
    final textDir = widget.rtl ? TextDirection.rtl : TextDirection.ltr;

    final firstOfMonth = DateTime(_month.year, _month.month, 1);
    final daysInMonth = DateTime(_month.year, _month.month + 1, 0).day;
    // offset: الأحد بداية. Dart weekday: الاثنين=1..الأحد=7. نريد الأحد=0.
    final startOffset =
        firstOfMonth.weekday % 7; // الأحد(7)->0, الاثنين(1)->1 ...
    final today = _dateOnly(DateTime.now());

    return Directionality(
      textDirection: textDir,
      child: Column(
        children: [
          Row(children: [
            IconButton(
                icon: const Icon(Icons.chevron_left), onPressed: _prevMonth),
            Expanded(
              child: Center(
                child: Text(
                  '${months[_month.month - 1]} ${_month.year}',
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w800),
                ),
              ),
            ),
            IconButton(
                icon: const Icon(Icons.chevron_right), onPressed: _nextMonth),
          ]),
          const SizedBox(height: 4),
          Row(
            children: weekdays
                .map((w) => Expanded(
                      child: Center(
                        child: Text(w,
                            style: const TextStyle(
                                color: AppColors.textMid,
                                fontSize: 12,
                                fontWeight: FontWeight.w600)),
                      ),
                    ))
                .toList(),
          ),
          const SizedBox(height: 6),
          ...() {
            final cells = <Widget>[];
            final total = startOffset + daysInMonth;
            final rows = ((total + 6) / 7).floor();
            for (var r = 0; r < rows; r++) {
              final rowChildren = <Widget>[];
              for (var c = 0; c < 7; c++) {
                final index = r * 7 + c;
                final dayNum = index - startOffset + 1;
                if (dayNum < 1 || dayNum > daysInMonth) {
                  rowChildren.add(const Expanded(child: SizedBox(height: 38)));
                } else {
                  final d = DateTime(_month.year, _month.month, dayNum);
                  final isSel = _selected.year == d.year &&
                      _selected.month == d.month &&
                      _selected.day == d.day;
                  final isToday = today.year == d.year &&
                      today.month == d.month &&
                      today.day == d.day;
                  final isHighlight =
                      widget.highlightWeekdays?.contains(d.weekday) ?? false;
                  final disabled = d.isBefore(widget.firstDate) ||
                      d.isAfter(widget.lastDate);
                  rowChildren.add(Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(2),
                      child: GestureDetector(
                        onTap: disabled ? null : () => _select(d),
                        child: Container(
                          height: 34,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: isSel
                                ? Brand.primary(context)
                                : (isHighlight
                                    ? AppColors.success.withValues(alpha: .12)
                                    : null),
                            border: isToday && !isSel
                                ? Border.all(
                                    color: Brand.primary(context), width: 1)
                                : null,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '$dayNum', // رقم غربي دائماً
                            style: TextStyle(
                              color: disabled
                                  ? AppColors.textLow
                                  : (isSel ? Colors.white : AppColors.textMid),
                              fontWeight: isSel || isToday
                                  ? FontWeight.w800
                                  : FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ));
                }
              }
              cells.add(Row(children: rowChildren));
              cells.add(const SizedBox(height: 2));
            }
            return cells;
          }(),
        ],
      ),
    );
  }
}
