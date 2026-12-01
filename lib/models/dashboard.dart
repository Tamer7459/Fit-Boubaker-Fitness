import 'member.dart';

class Dashboard {
  final num monthlyRevenue;
  final int total, active, expiringSoon, expired, newThisMonth;
  final List<Member> recent, expiredWeek;

  Dashboard({
    this.monthlyRevenue = 0,
    this.total = 0,
    this.active = 0,
    this.expiringSoon = 0,
    this.expired = 0,
    this.newThisMonth = 0,
    this.recent = const [],
    this.expiredWeek = const [],
  });

  static int _i(dynamic v) => v is num ? v.toInt() : int.tryParse('$v') ?? 0;
  static List<Member> _list(dynamic v) => v is List
      ? v
          .whereType<Map>()
          .map((e) => Member.fromJson(Map<String, dynamic>.from(e)))
          .toList()
      : <Member>[];

  factory Dashboard.fromJson(Map<String, dynamic> j) {
    final d = (j['data'] is Map) ? Map<String, dynamic>.from(j['data']) : j;
    return Dashboard(
      monthlyRevenue:
          num.tryParse('${d['monthlyRevenue'] ?? d['revenue'] ?? 0}') ?? 0,
      total: _i(d['totalMembers'] ?? d['total']),
      active: _i(d['activeMembers'] ?? d['active']),
      expiringSoon: _i(d['expiringSoon'] ?? d['expiring']),
      expired: _i(d['expiredMembers'] ?? d['expired']),
      newThisMonth: _i(d['newThisMonth'] ?? d['newMembers']),
      recent: _list(d['recentMembers'] ?? d['recent']),
      expiredWeek: _list(d['expiredThisWeek'] ?? d['expiredWeek']),
    );
  }
}
