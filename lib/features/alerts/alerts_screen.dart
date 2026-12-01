import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/data/models.dart';
import '../../core/data/repository.dart';
import '../../core/l10n/settings_controller.dart';
import '../../core/theme/colors.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/member_avatar.dart';
import '../../widgets/status_chip.dart';
import '../members/member_actions.dart';
import '../members/member_detail_screen.dart';

class AlertsScreen extends StatefulWidget {
  const AlertsScreen({super.key});
  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {
  DashboardStats? _stats;
  late final Repository _repo;

  @override
  void initState() {
    super.initState();
    _repo = context.read<Repository>();
    _repo.changes.addListener(_load);
    _load();
  }

  void _load() async {
    final s = await _repo.dashboard();
    if (mounted) setState(() => _stats = s);
  }

  @override
  void dispose() {
    _repo.changes.removeListener(_load);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = _stats;
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: RefreshIndicator(
        onRefresh: () => _repo.sync(force: true),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 54, 18, 130),
          children: [
            Text(context.t('nav_alerts'),
                style:
                    const TextStyle(fontSize: 27, fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text(context.t('overview'),
                style: const TextStyle(
                    color: AppColors.textLow,
                    fontSize: 13,
                    fontWeight: FontWeight.w500)),
            const SizedBox(height: 20),
            if (s == null)
              const Padding(
                padding: EdgeInsets.only(top: 40),
                child: Center(child: CircularProgressIndicator()),
              )
            else ...[
              SizedBox(
                height: 92,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _mini(context, context.t('expiringSoon'), s.expiring.length,
                        AppColors.warning, Icons.timer_outlined),
                    const SizedBox(width: 10),
                    _mini(context, context.t('expired'), s.expiredList.length,
                        AppColors.danger, Icons.event_busy_rounded),
                    const SizedBox(width: 10),
                    _mini(context, context.t('latePayers'), s.latePayers.length,
                        Brand.primary(context), Icons.payments_outlined),
                    const SizedBox(width: 10),
                    _mini(
                        context,
                        context.t('birthdays'),
                        s.presentToday.length,
                        Brand.accent(context),
                        Icons.how_to_reg_rounded),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              _section(
                context,
                context.t('expiringSoon'),
                s.expiring,
                AppColors.warning,
                (m) => '$m ${m.daysRemaining} ${context.t('daysLeft')}',
              ),
              _section(
                context,
                context.t('expired'),
                s.expiredList,
                AppColors.danger,
                (m) => m.fullName,
              ),
              _section(
                context,
                context.t('latePayers'),
                s.latePayers,
                Brand.primary(context),
                (m) => m.fullName,
                allowPay: true,
              ),
              _section(
                context,
                context.t('birthdays'),
                s.presentToday,
                AppColors.success,
                (m) => m.fullName,
                isPresent: true,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _mini(BuildContext context, String label, int count, Color color,
          IconData icon) =>
      Container(
        width: 128,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.dark
              ? AppColors.card
              : Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
              color: Theme.of(context).brightness == Brightness.dark
                  ? AppColors.borderDark
                  : AppColors.border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(
                  alpha: Theme.of(context).brightness == Brightness.dark
                      ? .2
                      : .04),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(icon, color: color, size: 18),
            const Spacer(),
            Text('$count',
                style: TextStyle(
                    color: color, fontSize: 20, fontWeight: FontWeight.w800)),
          ]),
          const Spacer(),
          Text(label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  color: AppColors.textMid,
                  fontSize: 12,
                  fontWeight: FontWeight.w600)),
        ]),
      );

  Widget _section(
    BuildContext context,
    String title,
    List<Member> members,
    Color color,
    String Function(Member) label, {
    bool allowPay = false,
    bool isPresent = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: color.withValues(alpha: .13),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(_iconFor(color, isPresent), color: color, size: 17),
          ),
          const SizedBox(width: 10),
          Text(title,
              style:
                  const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
          const SizedBox(width: 8),
          StatusChip('${members.length}', color),
        ]),
        const SizedBox(height: 10),
        if (members.isEmpty)
          GlassCard(
            radius: 22,
            padding: const EdgeInsets.all(18),
            child: Row(children: [
              const Icon(Icons.check_circle_outline_rounded,
                  color: AppColors.success, size: 20),
              const SizedBox(width: 10),
              Text(context.t('noData'),
                  style: const TextStyle(color: AppColors.textMid)),
            ]),
          )
        else
          GlassCard(
            radius: 24,
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(
              children: [
                for (var i = 0; i < members.take(12).length; i++) ...[
                  if (i > 0)
                    Divider(
                        height: 1,
                        indent: 62,
                        endIndent: 16,
                        color: Theme.of(context).dividerColor),
                  _memberRow(context, members[i], label, allowPay, isPresent),
                ],
              ],
            ),
          ),
      ]),
    );
  }

  IconData _iconFor(Color c, bool isPresent) {
    if (isPresent) return Icons.how_to_reg_rounded;
    if (c == AppColors.warning) return Icons.timer_outlined;
    if (c == AppColors.danger) return Icons.event_busy_rounded;
    return Icons.payments_outlined;
  }

  Widget _memberRow(
    BuildContext context,
    Member m,
    String Function(Member) label,
    bool allowPay,
    bool isPresent,
  ) =>
      InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => MemberDetailScreen(member: m)),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 9, 12, 9),
          child: Row(children: [
            MemberAvatar(name: m.fullName, size: 38),
            const SizedBox(width: 10),
            Expanded(
              child: Text(label(m),
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 13.5)),
            ),
            if (allowPay)
              InkResponse(
                onTap: () => MemberActions.pay(context, m),
                radius: 20,
                child: Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: AppColors.success.withValues(alpha: .12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.payments_outlined,
                      color: AppColors.success, size: 17),
                ),
              ),
            if (isPresent)
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 4),
                child: Icon(Icons.check_circle_rounded,
                    color: AppColors.success, size: 19),
              ),
            const Icon(Icons.chevron_right_rounded,
                color: AppColors.textLow, size: 18),
          ]),
        ),
      );
}
