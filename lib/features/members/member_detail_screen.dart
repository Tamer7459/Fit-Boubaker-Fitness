import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/data/models.dart';
import '../../core/data/repository.dart';
import '../../core/l10n/settings_controller.dart';
import '../../core/theme/colors.dart';
import '../../core/utils/format.dart';
import '../../widgets/animated_press_button.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/member_avatar.dart';
import '../../widgets/ring_progress.dart';
import '../../widgets/status_chip.dart';
import 'edit_member_screen.dart';
import 'member_actions.dart';

class MemberDetailScreen extends StatefulWidget {
  final Member member;
  const MemberDetailScreen({super.key, required this.member});

  @override
  State<MemberDetailScreen> createState() => _MemberDetailScreenState();
}

class _MemberDetailScreenState extends State<MemberDetailScreen> {
  late Member _m;
  List<WeightEntry> _weights = [];
  int _visits = 0;
  late final Repository _repo;

  @override
  void initState() {
    super.initState();
    _m = widget.member;
    _repo = context.read<Repository>();
    _repo.changes.addListener(_reloadLocal);
    _load();
  }

  void _reloadLocal() {
    if (mounted) _load();
  }

  @override
  void dispose() {
    _repo.changes.removeListener(_reloadLocal);
    super.dispose();
  }

  Future<void> _load() async {
    final fresh = await _repo.member(_m.id);
    final weights = await _repo.weightsFor(_m.id);
    final visits = await _repo.attendanceFor(_m.id);
    if (!mounted) return;
    setState(() {
      if (fresh != null) _m = fresh;
      _weights = weights;
      _visits = visits.length;
    });
  }

  Future<void> _open(String url) async {
    final u = Uri.parse(url);
    if (await canLaunchUrl(u)) {
      await launchUrl(u, mode: LaunchMode.externalApplication);
    }
  }

  String get _waNumber {
    var p = _m.phone.replaceAll(RegExp(r'[^0-9]'), '');
    if (p.startsWith('0') && p.length > 9) p = '213${p.substring(1)}';
    return p;
  }

  Future<void> _addWeight() async {
    final controller = TextEditingController(
      text: _m.weight > 0 ? _m.weight.toString() : '',
    );
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        title: Text(context.t('addWeight')),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          autofocus: true,
          decoration: InputDecoration(labelText: context.t('weight')),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(d, false),
              child: Text(context.t('cancel'))),
          FilledButton(
              onPressed: () => Navigator.pop(d, true),
              child: Text(context.t('save'))),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      final value = num.tryParse(controller.text.trim());
      if (value != null) await _repo.addWeight(_m.id, value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final days = _m.daysRemaining;
    final loc = context.settings.lang;
    final ratio = (days / _m.durationDays).clamp(0, 1).toDouble();
    return Scaffold(
      appBar: AppBar(
        title: Text(context.t('nav_members'),
            style: const TextStyle(fontWeight: FontWeight.w700)),
        actions: [
          IconButton(
            tooltip: context.t('editMember'),
            icon: const Icon(Icons.edit_outlined),
            onPressed: () async {
              final changed = await Navigator.push<bool>(
                context,
                MaterialPageRoute(
                  builder: (_) => EditMemberScreen(member: _m),
                ),
              );
              if (changed == true && mounted) await _load();
            },
          ),
        ],
      ),
      body: ListView(
          padding: const EdgeInsets.fromLTRB(18, 4, 18, 40),
          children: [
            _profile(days),
            const SizedBox(height: 14),
            Row(children: [
              Expanded(
                child: AnimatedPressButtonIcon(
                  onPressed: () => _open('tel:${_m.phone}'),
                  icon: const Icon(Icons.call_rounded, size: 19),
                  label: Text(context.t('call')),
                  backgroundColor: Brand.primary(context),
                  foregroundColor: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AnimatedPressButtonIcon(
                  onPressed: () => _open('https://wa.me/$_waNumber'),
                  icon: const Icon(Icons.chat_rounded, size: 19),
                  label: Text(context.t('whatsapp')),
                  backgroundColor: const Color(0xFF25D366),
                  foregroundColor: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ]),
            const SizedBox(height: 14),
            GlassCard(
              radius: 26,
              child: Row(children: [
                RingProgress(
                  value: ratio,
                  size: 104,
                  stroke: 11,
                  colors: days < 0
                      ? const [AppColors.danger, AppColors.danger]
                      : [Brand.primary(context), Brand.mint(context)],
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Text('${days < 0 ? 0 : days}',
                        style: const TextStyle(
                            fontSize: 28, fontWeight: FontWeight.w800)),
                    Text(context.t('daysLeft'),
                        style: const TextStyle(
                            fontSize: 10, color: AppColors.textMid)),
                  ]),
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _kv(
                            context.t('subStart'),
                            formatDate(
                                _m.subscriptionStart.toIso8601String(), loc)),
                        _kv(
                            context.t('subEnd'),
                            formatDate(
                                _m.subscriptionEnd.toIso8601String(), loc)),
                        _kv(context.t('price'), money(_m.price)),
                        _kv(context.t('attendance'), '$_visits'),
                      ]),
                ),
              ]),
            ),
            const SizedBox(height: 14),
            GlassCard(
              radius: 26,
              child: Column(children: [
                _kv(context.t('phone'), _m.phone),
                if (_m.email != null) _kv(context.t('email'), _m.email!),
                if (_m.bloodType != null)
                  _kv(context.t('bloodType'), _m.bloodType!),
                if (_m.groupName != null)
                  _kv(context.t('group'), _m.groupName!),
                if (_m.weight > 0) _kv(context.t('weight'), '${_m.weight} kg'),
              ]),
            ),
            const SizedBox(height: 14),
            GlassCard(
              radius: 26,
              child: Column(children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(context.t('weightHistory'),
                        style: const TextStyle(fontWeight: FontWeight.w800)),
                    TextButton.icon(
                      onPressed: _addWeight,
                      icon: const Icon(Icons.add, size: 18),
                      label: Text(context.t('addWeight')),
                    ),
                  ],
                ),
                if (_weights.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(context.t('noData'),
                        style: const TextStyle(color: AppColors.textMid)),
                  )
                else
                  ..._weights.take(6).map(
                        (w) => _kv(
                          formatDate(w.recordedAt.toIso8601String(), loc),
                          '${w.weight} kg',
                        ),
                      ),
              ]),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 54,
              child: AnimatedPressButtonOutlined(
                onPressed: () async {
                  if (await MemberActions.pay(context, _m) && context.mounted) {
                    await _load();
                  }
                },
                borderRadius: BorderRadius.circular(16),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.payments_outlined, size: 20),
                    const SizedBox(width: 10),
                    Text(context.t('recordPayment')),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: AnimatedPressButton(
                onPressed: () async {
                  if (await MemberActions.renew(context, _m) &&
                      context.mounted) {
                    await _load();
                  }
                },
                gradient: Brand.gradient(context),
                foregroundColor: Colors.white,
                borderRadius: BorderRadius.circular(18),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.autorenew_rounded, size: 21),
                    const SizedBox(width: 10),
                    Text(context.t('renew'),
                        style: const TextStyle(
                            fontSize: 17, fontWeight: FontWeight.w800)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 54,
              child: AnimatedPressButtonOutlined(
                onPressed: () async {
                  if (await MemberActions.attendance(context, _m) &&
                      context.mounted) {
                    await _load();
                  }
                },
                borderRadius: BorderRadius.circular(16),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.how_to_reg, size: 20),
                    const SizedBox(width: 10),
                    Text(context.t('markAttendance')),
                  ],
                ),
              ),
            ),
            if (_m.history.isNotEmpty) ...[
              const SizedBox(height: 22),
              Text(context.t('history'),
                  style: const TextStyle(
                      fontSize: 17, fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              GlassCard(
                radius: 24,
                child: Column(
                  children: _m.history
                      .take(6)
                      .map(
                        (h) => _kv(
                          '${h.action} • ${formatDate(h.date.toIso8601String(), loc)}',
                          money(h.price),
                        ),
                      )
                      .toList(),
                ),
              ),
            ],
            const SizedBox(height: 18),
            GlassCard(
              radius: 22,
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(children: [
                ListTile(
                  leading: const Icon(Icons.cancel_outlined,
                      color: AppColors.warning),
                  title: Text(context.t('cancelSub')),
                  onTap: () async {
                    if (await MemberActions.cancel(context, _m) &&
                        context.mounted) {
                      await _load();
                    }
                  },
                ),
                Divider(height: 1, color: Theme.of(context).dividerColor),
                ListTile(
                  leading:
                      const Icon(Icons.delete_outline, color: AppColors.danger),
                  title: Text(context.t('deleteMember'),
                      style: const TextStyle(color: AppColors.danger)),
                  onTap: () async {
                    if (await MemberActions.delete(context, _m) &&
                        context.mounted) {
                      Navigator.pop(context);
                    }
                  },
                ),
              ]),
            ),
          ]),
    );
  }

  Widget _profile(int days) {
    return Container(
      decoration: BoxDecoration(
        gradient: Brand.hero(context),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Brand.primary(context).withValues(alpha: .30),
            blurRadius: 28,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Stack(children: [
          Positioned(
            top: -60,
            right: -40,
            child: Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: .10),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(children: [
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: .28),
                ),
                child: MemberAvatar(name: _m.fullName, size: 62),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_m.fullName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 19,
                              fontWeight: FontWeight.w800)),
                      const SizedBox(height: 4),
                      Row(children: [
                        const Icon(Icons.phone_outlined,
                            color: Colors.white70, size: 13),
                        const SizedBox(width: 5),
                        Text(_m.phone,
                            style: const TextStyle(
                                color: Colors.white70, fontSize: 12.5)),
                      ]),
                      const SizedBox(height: 10),
                      StatusChip(
                        days < 0
                            ? context.t('expired')
                            : '$days ${context.t('daysLeft')}',
                        Colors.white,
                      ),
                    ]),
              ),
            ]),
          ),
        ]),
      ),
    );
  }

  Widget _kv(String k, String v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child:
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(k,
              style: const TextStyle(color: AppColors.textMid, fontSize: 13)),
          Flexible(
            child: Text(v,
                textAlign: TextAlign.end,
                style: const TextStyle(
                    fontWeight: FontWeight.w700, fontSize: 13.5)),
          ),
        ]),
      );
}
