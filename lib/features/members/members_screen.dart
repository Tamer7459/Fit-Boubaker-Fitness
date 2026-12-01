import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/data/models.dart';
import '../../core/data/repository.dart';
import '../../core/l10n/settings_controller.dart';
import '../../core/theme/colors.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/member_avatar.dart';
import '../../widgets/status_chip.dart';
import 'add_member_screen.dart';
import 'member_actions.dart';
import 'member_detail_screen.dart';

class MembersScreen extends StatefulWidget {
  const MembersScreen({super.key});
  @override
  State<MembersScreen> createState() => _MembersScreenState();
}

class _MembersScreenState extends State<MembersScreen> {
  final _all = <Member>[];
  List<Member> _shown = [];
  String _filter = 'all', _q = '';
  Timer? _deb;
  late final Repository _repo;

  @override
  void initState() {
    super.initState();
    _repo = context.read<Repository>();
    _repo.changes.addListener(_onDataChanged);
    _load();
  }

  void _onDataChanged() {
    if (mounted) _load();
  }

  @override
  void dispose() {
    _deb?.cancel();
    _repo.changes.removeListener(_onDataChanged);
    super.dispose();
  }

  Future<void> _load() async {
    final list = await _repo.members();
    if (!mounted) return;
    setState(() {
      _all
        ..clear()
        ..addAll(list);
      _apply();
    });
  }

  void _apply() {
    final q = _q.toLowerCase();
    _shown = _all.where((m) {
      final matches = q.isEmpty ||
          m.fullName.toLowerCase().contains(q) ||
          m.phone.contains(q);
      final statusOk = _filter == 'all' ||
          (_filter == 'active' && m.isActive) ||
          (_filter == 'expiring' && m.expiringSoon) ||
          (_filter == 'expired' && m.isExpired);
      return matches && statusOk;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final chips = {
      'all': context.t('all'),
      'active': context.t('active'),
      'expiring': context.t('expiringSoon'),
      'expired': context.t('expired'),
    };
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(18, 54, 18, 12),
        child: Row(children: [
          Text(context.t('nav_members'),
              style:
                  const TextStyle(fontSize: 27, fontWeight: FontWeight.w800)),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
            decoration: BoxDecoration(
              color: Brand.primary(context).withValues(alpha: .12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text('${_shown.length}',
                style: TextStyle(
                    color: Brand.primary(context),
                    fontWeight: FontWeight.w800,
                    fontSize: 12)),
          ),
          const Spacer(),
          InkResponse(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AddMemberScreen()),
            ),
            radius: 30,
            child: Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                gradient: Brand.gradient(context),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Brand.primary(context).withValues(alpha: .35),
                    blurRadius: 16,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: const Icon(Icons.person_add_alt_1_rounded,
                  color: Colors.white, size: 22),
            ),
          ),
        ]),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(18, 0, 18, 12),
        child: TextField(
          decoration: InputDecoration(
              hintText: context.t('search'),
              prefixIcon: const Icon(Icons.search_rounded),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 18, vertical: 14)),
          onChanged: (v) {
            _deb?.cancel();
            _deb = Timer(const Duration(milliseconds: 200), () {
              _q = v.trim();
              if (mounted) setState(_apply);
            });
          },
        ),
      ),
      SizedBox(
        height: 44,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          children: chips.entries
              .map((e) => Padding(
                    padding: const EdgeInsetsDirectional.only(end: 8),
                    child: _chip(
                      label: e.value,
                      selected: _filter == e.key,
                      dark: dark,
                      onTap: () => setState(() {
                        _filter = e.key;
                        _apply();
                      }),
                    ),
                  ))
              .toList(),
        ),
      ),
      const SizedBox(height: 6),
      Expanded(
        child: RefreshIndicator(
          onRefresh: () => _repo.sync(force: true),
          child: _shown.isEmpty
              ? ListView(children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 60),
                    child: Column(children: [
                      const Icon(Icons.groups_2_outlined,
                          size: 54, color: AppColors.textLow),
                      const SizedBox(height: 12),
                      Text(context.t('noData'),
                          style: const TextStyle(color: AppColors.textMid)),
                    ]),
                  )
                ])
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(18, 6, 18, 130),
                  itemCount: _shown.length,
                  itemBuilder: (c, i) => _card(c, _shown[i]),
                ),
        ),
      ),
    ]);
  }

  Widget _chip({
    required String label,
    required bool selected,
    required bool dark,
    required VoidCallback onTap,
  }) =>
      GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            gradient: selected ? Brand.gradient(context) : null,
            color: selected ? null : (dark ? AppColors.cardHigh : Colors.white),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(
                color: selected
                    ? Colors.transparent
                    : (dark ? AppColors.borderDark : AppColors.border)),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: Brand.primary(context).withValues(alpha: .30),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : AppColors.textMid,
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
        ),
      );

  Widget _card(BuildContext context, Member m) {
    final days = m.daysRemaining;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Dismissible(
        key: ValueKey(m.id),
        background: _swipeBg(
            AppColors.success, Icons.payments_outlined, Alignment.centerLeft),
        secondaryBackground: _swipeBg(
            Brand.primary(context), Icons.autorenew, Alignment.centerRight),
        confirmDismiss: (dir) async {
          if (dir == DismissDirection.startToEnd) {
            await MemberActions.pay(context, m);
          } else {
            await MemberActions.renew(context, m);
          }
          return false;
        },
        child: GlassCard(
          radius: 22,
          padding: const EdgeInsets.all(12),
          onTap: () async {
            await Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => MemberDetailScreen(member: m)),
            );
            _load();
          },
          child: Row(children: [
            MemberAvatar(name: m.fullName, size: 48),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(m.fullName,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 15.5),
                        overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 3),
                    Row(children: [
                      const Icon(Icons.phone_outlined,
                          size: 12, color: AppColors.textLow),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(m.phone,
                            style: const TextStyle(
                                color: AppColors.textMid, fontSize: 12.5),
                            overflow: TextOverflow.ellipsis),
                      ),
                    ]),
                  ]),
            ),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              StatusChip(
                days < 0
                    ? context.t('expired')
                    : '$days ${context.t('daysLeft')}',
                StatusChip.forDays(days),
              ),
              if (!m.isPaid)
                Padding(
                  padding: const EdgeInsets.only(top: 5),
                  child: Text(context.t('notPaid'),
                      style: const TextStyle(
                          color: AppColors.danger,
                          fontSize: 11,
                          fontWeight: FontWeight.w600)),
                ),
            ]),
            const SizedBox(width: 2),
            const Icon(Icons.chevron_right_rounded,
                size: 18, color: AppColors.textLow),
          ]),
        ),
      ),
    );
  }

  Widget _swipeBg(Color c, IconData i, Alignment a) => Container(
        alignment: a,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        decoration: BoxDecoration(
            color: c.withValues(alpha: .18),
            borderRadius: BorderRadius.circular(22)),
        child: Icon(i, color: c, size: 26),
      );
}
