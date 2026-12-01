import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/data/models.dart';
import '../../core/data/repository.dart';
import '../../core/l10n/settings_controller.dart';
import '../../core/services/widget_service.dart';
import '../../core/theme/colors.dart';
import '../../widgets/animated_press_button.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/member_avatar.dart';
import '../../widgets/ring_progress.dart';
import '../../widgets/status_chip.dart';
import '../members/add_member_screen.dart';
import '../members/member_detail_screen.dart';
import '../auth/auth_controller.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  DashboardStats? _stats;
  bool _loading = true;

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
    _repo.changes.removeListener(_onDataChanged);
    super.dispose();
  }

  Future<void> _load() async {
    final stats = await _repo.dashboard();
    await WidgetService.push(stats);
    if (mounted) {
      setState(() {
        _stats = stats;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final d = _stats;
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: RefreshIndicator(
        onRefresh: () => _repo.sync(force: true),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 54, 18, 120),
          children: [
            _header(context),
            const SizedBox(height: 22),
            if (d == null)
              Padding(
                padding: const EdgeInsets.only(top: 80),
                child: Center(
                  child: _loading
                      ? const CircularProgressIndicator()
                      : Text(context.t('error')),
                ),
              )
            else ...[
              _hero(context, d),
              const SizedBox(height: 16),
              Row(children: [
                Expanded(
                    child: _tile(context.t('activeMembers'), '${d.active}',
                        AppColors.success, Icons.bolt_rounded)),
                const SizedBox(width: 14),
                Expanded(
                    child: _tile(context.t('expiringSoon'), '${d.expiringSoon}',
                        AppColors.warning, Icons.timer_outlined)),
              ]),
              const SizedBox(height: 14),
              Row(children: [
                Expanded(
                    child: _tile(context.t('expired'), '${d.expired}',
                        AppColors.danger, Icons.event_busy_rounded)),
                const SizedBox(width: 14),
                Expanded(
                    child: _tile(
                        context.t('attendanceToday'),
                        '${d.attendanceToday}',
                        Brand.accent(context),
                        Icons.how_to_reg_rounded)),
              ]),
              if (d.latePayers.isNotEmpty) ...[
                const SizedBox(height: 26),
                _sectionHeader(context.t('latePayers'), d.latePayers.length),
                ...d.latePayers.take(5).map((m) => _row(context, m)),
              ],
              if (d.presentToday.isNotEmpty) ...[
                const SizedBox(height: 26),
                _sectionHeader(context.t('birthdays'), d.presentToday.length),
                ...d.presentToday.map((m) => _row(context, m)),
              ],
              if (d.expiring.isNotEmpty) ...[
                const SizedBox(height: 26),
                _sectionHeader(context.t('expiringSoon'), d.expiring.length),
                ...d.expiring.map((m) => _row(context, m)),
              ],
              if (d.recent.isNotEmpty) ...[
                const SizedBox(height: 26),
                _sectionHeader(context.t('recentMembers'), d.recent.length),
                ...d.recent.map((m) => _row(context, m)),
              ],
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: AnimatedPressButtonIcon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AddMemberScreen()),
                  ),
                  icon: const Icon(Icons.person_add_alt_1, size: 21),
                  label: Text(
                    context.t('addMember'),
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  gradient: Brand.gradient(context),
                  foregroundColor: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ],
        ),
      ),
    );
  }

  Widget _header(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final auth = context.watch<AuthController>();
    final accountName = (auth.user?.displayName ?? '').trim();
    final name = accountName.isNotEmpty ? accountName : 'بوبكر';
    final greeting = context.settings.lang == 'ar'
        ? 'أهلاً $name 👋'
        : context.settings.lang == 'fr'
            ? 'Bienvenue $name 👋'
            : 'Welcome $name 👋';
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(greeting,
                  style: const TextStyle(
                      fontSize: 27, fontWeight: FontWeight.w800, height: 1.15)),
              const SizedBox(height: 4),
              Text(context.t('overview'),
                  style: TextStyle(
                      color: dark ? AppColors.textMid : AppColors.textLow,
                      fontSize: 13,
                      fontWeight: FontWeight.w500)),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: dark ? AppColors.card : Colors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: dark ? .25 : .06),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
            border: Border.all(
                color: dark ? AppColors.borderDark : AppColors.border),
          ),
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              gradient: Brand.gradient(context),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.fitness_center_rounded,
                color: Colors.white, size: 22),
          ),
        ),
      ],
    );
  }

  Widget _sectionHeader(String s, int count) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(children: [
          Text(s,
              style:
                  const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
            decoration: BoxDecoration(
              color: Brand.primary(context).withValues(alpha: .12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text('$count',
                style: TextStyle(
                    color: Brand.primary(context),
                    fontWeight: FontWeight.w800,
                    fontSize: 12)),
          ),
        ]),
      );

  Widget _hero(BuildContext context, DashboardStats d) {
    final ratio = d.total == 0 ? 0.0 : d.active / d.total;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Brand.primary(context).withValues(alpha: .30),
            blurRadius: 30,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: Stack(children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(gradient: Brand.hero(context)),
            ),
          ),
          Positioned(
            top: -70,
            right: -50,
            child: _circle(170, Colors.white.withValues(alpha: .10)),
          ),
          Positioned(
            bottom: -80,
            left: -40,
            child: _circle(160, Colors.white.withValues(alpha: .08)),
          ),
          Padding(
            padding: const EdgeInsets.all(22),
            child: Row(children: [
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        const Icon(Icons.auto_graph_rounded,
                            color: Colors.white70, size: 16),
                        const SizedBox(width: 6),
                        Text(context.t('monthlyRevenue'),
                            style: const TextStyle(
                                color: Colors.white70,
                                fontWeight: FontWeight.w600,
                                fontSize: 13)),
                      ]),
                      const SizedBox(height: 10),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(money(d.monthlyRevenue),
                            style: const TextStyle(
                                fontSize: 31,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                                height: 1.05)),
                      ),
                      const SizedBox(height: 8),
                      Text('${context.t('today')}: ${money(d.todayRevenue)}',
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 13)),
                      const SizedBox(height: 12),
                      StatusChip(
                          '+${d.newThisMonth} ${context.t('newThisMonth')}',
                          Colors.white),
                    ]),
              ),
              const SizedBox(width: 14),
              RingProgress(
                value: ratio,
                size: 94,
                stroke: 10,
                colors: const [Colors.white, Color(0xFFBDF3E7)],
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Text('${(ratio * 100).round()}%',
                      style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          fontSize: 18)),
                ]),
              ),
            ]),
          ),
        ]),
      ),
    );
  }

  Widget _circle(double size, Color color) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(shape: BoxShape.circle, color: color),
      );

  Widget _tile(String label, String value, Color c, IconData icon) => GlassCard(
        radius: 24,
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            IconTile(icon: icon, color: c),
            const Spacer(),
            const Icon(Icons.north_east_rounded,
                size: 16, color: AppColors.textLow),
          ]),
          const SizedBox(height: 14),
          Text(value,
              style: const TextStyle(
                  fontSize: 28, fontWeight: FontWeight.w800, height: 1)),
          const SizedBox(height: 5),
          Text(label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  color: AppColors.textMid,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600)),
        ]),
      );

  Widget _row(BuildContext context, Member m) {
    final days = m.daysRemaining;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GlassCard(
        radius: 20,
        padding: const EdgeInsets.all(12),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => MemberDetailScreen(member: m)),
        ),
        child: Row(children: [
          MemberAvatar(name: m.fullName, size: 44),
          const SizedBox(width: 12),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(m.fullName,
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 14.5),
                  overflow: TextOverflow.ellipsis),
              const SizedBox(height: 2),
              Text(m.phone,
                  style:
                      const TextStyle(color: AppColors.textMid, fontSize: 12)),
            ]),
          ),
          StatusChip(
            days < 0 ? context.t('expired') : '$days ${context.t('daysLeft')}',
            StatusChip.forDays(days),
          ),
        ]),
      ),
    );
  }
}
