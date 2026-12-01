import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/data/models.dart';
import '../../core/data/repository.dart';
import '../../core/l10n/settings_controller.dart';
import '../../core/theme/colors.dart';
import '../../widgets/animated_press_button.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/member_avatar.dart';
import '../../widgets/western_calendar.dart';

/// جدول الحصص: الأحد / الثلاثاء / الخميس
/// الفوج الأول: 7-8 مساءً، الفوج الثاني: 8-9 مساءً
class SessionsScreen extends StatefulWidget {
  const SessionsScreen({super.key});
  @override
  State<SessionsScreen> createState() => _SessionsScreenState();
}

class _SessionsScreenState extends State<SessionsScreen> {
  late final Repository _repo;
  List<Member> _members = [];
  List<AttendanceRecord> _attendance = [];
  DateTime _selectedDay = DateTime.now();
  bool _loading = true;

  // أيام الحصص: الأحد(7) الثلاثاء(2) الخميس(4) حسب weekday من Dart (الاثنين=1)
  static const _sessionWeekdays = {
    DateTime.sunday,
    DateTime.tuesday,
    DateTime.thursday
  };

  @override
  void initState() {
    super.initState();
    _repo = context.read<Repository>();
    _repo.changes.addListener(_onChanged);
    _load();
  }

  void _onChanged() {
    if (mounted) _load();
  }

  @override
  void dispose() {
    _repo.changes.removeListener(_onChanged);
    super.dispose();
  }

  Future<void> _load() async {
    final results = await Future.wait([
      _repo.members(),
      _repo.attendance(),
    ]);
    if (mounted) {
      setState(() {
        _members = results[0] as List<Member>;
        _attendance = results[1] as List<AttendanceRecord>;
        _loading = false;
      });
    }
  }

  bool _isSessionDay(DateTime day) => _sessionWeekdays.contains(day.weekday);

  /// هل الوقت الحالي داخل نطاق الحصة؟
  String? _activeSessionNow() {
    final now = DateTime.now();
    if (!_isSessionDay(now)) return null;
    final h = now.hour;
    if (h == 19) return 'first';
    if (h == 20) return 'second';
    return null;
  }

  bool _attended(String memberId, DateTime day) {
    return _attendance.any((a) =>
        a.memberId == memberId &&
        a.checkedAt.year == day.year &&
        a.checkedAt.month == day.month &&
        a.checkedAt.day == day.day);
  }

  bool _isFirstGroup(String g) =>
      g.contains('أول') ||
      g.toLowerCase().contains('premier') ||
      g.toLowerCase().contains('first') ||
      g == 'first' ||
      g == '1' ||
      g.trim() == 'الفوج الاول';

  bool _isSecondGroup(String g) =>
      g.contains('ثاني') ||
      g.toLowerCase().contains('deuxième') ||
      g.toLowerCase().contains('second') ||
      g == 'second' ||
      g == '2' ||
      g.trim() == 'الفوج الثاني';

  List<Member> _membersOf(String? groupKey) {
    return _members.where((m) {
      final g = (m.groupName ?? '').trim();
      if (groupKey == 'first') return _isFirstGroup(g);
      return _isSecondGroup(g);
    }).toList();
  }

  Future<void> _toggle(Member m) async {
    final existing = _attendance
        .where((a) =>
            a.memberId == m.id &&
            a.checkedAt.year == _selectedDay.year &&
            a.checkedAt.month == _selectedDay.month &&
            a.checkedAt.day == _selectedDay.day)
        .toList();
    if (existing.isNotEmpty) {
      for (final a in existing) {
        await _repo.removeAttendance(a.id);
      }
    } else {
      await _repo.markAttendance(m.id,
          note: 'session:${_activeSessionNow() ?? 'manual'}');
    }
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final active = _activeSessionNow();
    final sameDay = _isToday(_selectedDay);
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text(context.t('sessions'),
            style: const TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(18, 4, 18, 160),
              children: [
                GlassCard(
                  radius: 26,
                  padding: const EdgeInsets.all(18),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          IconTile(
                              icon: Icons.event_note_rounded,
                              color: Brand.primary(context)),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(context.t('sessionSchedule'),
                                style: const TextStyle(
                                    fontSize: 17, fontWeight: FontWeight.w800)),
                          ),
                        ]),
                        const SizedBox(height: 14),
                        _sessionRow(
                            context,
                            context.t('sessionFirst'),
                            context.t('sessionTimeFirst'),
                            Brand.primary(context)),
                        const SizedBox(height: 10),
                        _sessionRow(
                            context,
                            context.t('sessionSecond'),
                            context.t('sessionTimeSecond'),
                            Brand.accent(context)),
                        const SizedBox(height: 12),
                        Row(children: [
                          const Icon(Icons.info_outline_rounded,
                              size: 14, color: AppColors.textLow),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(context.t('sessionDays'),
                                style: const TextStyle(
                                    color: AppColors.textMid, fontSize: 12.5)),
                          ),
                        ]),
                      ]),
                ),
                const SizedBox(height: 16),
                GlassCard(
                  radius: 26,
                  padding: const EdgeInsets.all(12),
                  child: WesternCalendar(
                    initialDate: _selectedDay,
                    firstDate: DateTime(2024),
                    lastDate: DateTime.now().add(const Duration(days: 3650)),
                    highlightWeekdays: _sessionWeekdays,
                    onDateChanged: (d) => setState(() => _selectedDay = d),
                  ),
                ),
                const SizedBox(height: 16),
                if (!_isSessionDay(_selectedDay))
                  GlassCard(
                    radius: 24,
                    padding: const EdgeInsets.all(24),
                    child: Column(children: [
                      Container(
                        width: 54,
                        height: 54,
                        decoration: BoxDecoration(
                          color: Brand.accent(context).withValues(alpha: .14),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Icon(Icons.self_improvement_rounded,
                            color: Brand.accent(context), size: 28),
                      ),
                      const SizedBox(height: 14),
                      Text(context.t('noSessionToday'),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              color: AppColors.textMid,
                              fontWeight: FontWeight.w600)),
                    ]),
                  )
                else ...[
                  if (sameDay && active != null)
                    Container(
                      margin: const EdgeInsets.only(bottom: 14),
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        gradient: Brand.gradient(context),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color:
                                Brand.primary(context).withValues(alpha: .30),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Row(children: [
                        const Icon(Icons.play_circle_fill_rounded,
                            color: Colors.white, size: 24),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            '${context.t('activeNow')} — ${active == 'first' ? context.t('sessionFirst') : context.t('sessionSecond')}',
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 13.5),
                          ),
                        ),
                      ]),
                    ),
                  _group(context, 'first', context.t('sessionFirst'),
                      context.t('sessionTimeFirst')),
                  const SizedBox(height: 14),
                  _group(context, 'second', context.t('sessionSecond'),
                      context.t('sessionTimeSecond')),
                ],
              ],
            ),
    );
  }

  bool _isToday(DateTime d) {
    final n = DateTime.now();
    return d.year == n.year && d.month == n.month && d.day == n.day;
  }

  Widget _sessionRow(
          BuildContext context, String title, String time, Color c) =>
      Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: c.withValues(alpha: .08),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
                color: c.withValues(alpha: .16),
                borderRadius: BorderRadius.circular(12)),
            child: Icon(Icons.access_time_rounded, color: c, size: 19),
          ),
          const SizedBox(width: 12),
          Expanded(
              child: Text(title,
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 14))),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: c.withValues(alpha: .12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(time,
                style: TextStyle(
                    color: c, fontSize: 12, fontWeight: FontWeight.w700)),
          ),
        ]),
      );

  Widget _group(BuildContext context, String key, String title, String time) {
    final members = _membersOf(key);
    final present = members.where((m) => _attended(m.id, _selectedDay)).length;
    return GlassCard(
      radius: 26,
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
              child: Text(title,
                  style: const TextStyle(
                      fontSize: 17, fontWeight: FontWeight.w800))),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
            decoration: BoxDecoration(
                color: Brand.primary(context).withValues(alpha: .12),
                borderRadius: BorderRadius.circular(20)),
            child: Text('$present/${members.length}',
                style: TextStyle(
                    color: Brand.primary(context),
                    fontWeight: FontWeight.w800,
                    fontSize: 12.5)),
          ),
        ]),
        const SizedBox(height: 3),
        Text(time,
            style: const TextStyle(color: AppColors.textMid, fontSize: 12.5)),
        const SizedBox(height: 12),
        if (members.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(context.t('noData'),
                style: const TextStyle(color: AppColors.textMid, fontSize: 13)),
          )
        else
          ...members.map((m) {
            final done = _attended(m.id, _selectedDay);
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(children: [
                MemberAvatar(name: m.fullName, size: 38),
                const SizedBox(width: 10),
                Expanded(
                    child: Text(m.fullName,
                        style: const TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 14),
                        overflow: TextOverflow.ellipsis)),
                const SizedBox(width: 8),
                AnimatedPressButton(
                  onPressed: () => _toggle(m),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                  gradient: done ? Brand.gradient(context) : null,
                  backgroundColor: done
                      ? null
                      : Brand.primary(context).withValues(alpha: .10),
                  foregroundColor: done ? Colors.white : Brand.primary(context),
                  borderRadius: BorderRadius.circular(12),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(done ? Icons.check_circle_rounded : Icons.how_to_reg,
                          size: 15),
                      const SizedBox(width: 5),
                      Text(
                          done
                              ? context.t('present')
                              : context.t('markPresent'),
                          style: const TextStyle(
                              fontSize: 12, fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
              ]),
            );
          }),
      ]),
    );
  }
}
