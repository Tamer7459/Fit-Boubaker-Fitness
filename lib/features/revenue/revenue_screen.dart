import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/data/models.dart';
import '../../core/data/repository.dart';
import '../../core/l10n/settings_controller.dart';
import '../../core/theme/colors.dart';
import '../../core/utils/format.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/member_avatar.dart';

class RevenueScreen extends StatefulWidget {
  const RevenueScreen({super.key});
  @override
  State<RevenueScreen> createState() => _RevenueScreenState();
}

class _RevenueScreenState extends State<RevenueScreen> {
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
            Text(context.t('nav_revenue'),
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
              GlassCard(
                radius: 28,
                padding: const EdgeInsets.all(22),
                gradient: Brand.hero(context),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        const Icon(Icons.account_balance_wallet_outlined,
                            color: Colors.white70, size: 17),
                        const SizedBox(width: 7),
                        Text(context.t('monthlyRevenue'),
                            style: const TextStyle(
                                color: Colors.white70, fontSize: 13)),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.all(9),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: .16),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(Icons.trending_up_rounded,
                              color: Colors.white, size: 20),
                        ),
                      ]),
                      const SizedBox(height: 14),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(money(s.monthlyRevenue),
                            style: const TextStyle(
                                fontSize: 34,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                                height: 1.05)),
                      ),
                      const SizedBox(height: 10),
                      Text('${context.t('today')}: ${money(s.todayRevenue)}',
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 13)),
                    ]),
              ),
              const SizedBox(height: 16),
              Row(children: [
                Expanded(
                    child: _tile(
                        context.t('todayRevenue'),
                        money(s.todayRevenue),
                        AppColors.success,
                        Icons.today_rounded)),
                const SizedBox(width: 14),
                Expanded(
                    child: _tile(
                        context.t('attendanceToday'),
                        '${s.attendanceToday}',
                        Brand.accent(context),
                        Icons.how_to_reg_rounded)),
              ]),
              if (s.revenueByDay.isNotEmpty) ...[
                const SizedBox(height: 24),
                Text(context.t('monthlyRevenue'),
                    style: const TextStyle(
                        fontSize: 17, fontWeight: FontWeight.w800)),
                const SizedBox(height: 10),
                GlassCard(
                  radius: 26,
                  padding: const EdgeInsets.fromLTRB(18, 18, 18, 12),
                  child: SizedBox(
                    height: 150,
                    child: _bars(context, s.revenueByDay),
                  ),
                ),
              ],
              const SizedBox(height: 24),
              Text(context.t('recentPayments'),
                  style: const TextStyle(
                      fontSize: 17, fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              GlassCard(
                radius: 24,
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  children: [
                    for (var i = 0; i < s.recentPayments.length; i++) ...[
                      if (i > 0)
                        Divider(
                            height: 1,
                            indent: 58,
                            endIndent: 16,
                            color: Theme.of(context).dividerColor),
                      _payment(context, s.recentPayments[i]),
                    ],
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _bars(BuildContext context, Map<String, num> data) {
    final entries = data.entries.toList();
    final max = entries.fold<num>(1, (m, e) => e.value > m ? e.value : m);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: entries.map((e) {
        final h = (e.value / max * 112).clamp(8, 112).toDouble();
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Container(
                  height: h,
                  decoration: BoxDecoration(
                    gradient: Brand.gradient(context),
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(8)),
                  ),
                ),
                const SizedBox(height: 7),
                Text(e.key,
                    style: const TextStyle(
                        fontSize: 10.5,
                        color: AppColors.textMid,
                        fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _tile(String label, String value, Color c, IconData icon) => GlassCard(
        radius: 24,
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          IconTile(icon: icon, color: c),
          const SizedBox(height: 12),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(value,
                style: const TextStyle(
                    fontSize: 22, fontWeight: FontWeight.w800, height: 1)),
          ),
          const SizedBox(height: 5),
          Text(label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  color: AppColors.textMid,
                  fontSize: 12,
                  fontWeight: FontWeight.w600)),
        ]),
      );

  Widget _payment(BuildContext context, Payment p) => Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 16, 10),
        child: Row(children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.success.withValues(alpha: .12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.arrow_downward_rounded,
                color: AppColors.success, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              formatDate(p.paidAt.toIso8601String(), context.settings.lang),
              style:
                  const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5),
            ),
          ),
          Text(money(p.amount),
              style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                  color: Brand.primary(context))),
        ]),
      );
}
