import 'package:intl/intl.dart';

DateTime? _date(dynamic v) {
  if (v == null) return null;
  if (v is DateTime) return v;
  return DateTime.tryParse(v.toString());
}

num _num(dynamic v) => v is num ? v : num.tryParse('$v') ?? 0;
bool _bool(dynamic v) => v == true || v == 1 || '$v'.toLowerCase() == 'true';

class SubscriptionEvent {
  final DateTime date;
  final String action;
  final num price;
  final String? subscriptionType;

  SubscriptionEvent({
    required this.date,
    required this.action,
    this.price = 0,
    this.subscriptionType,
  });

  factory SubscriptionEvent.fromJson(Map<String, dynamic> j) =>
      SubscriptionEvent(
        date: _date(j['date']) ?? DateTime.now(),
        action: '${j['action'] ?? 'payment'}',
        price: _num(j['price']),
        subscriptionType: j['subscriptionType']?.toString(),
      );

  Map<String, dynamic> toJson() => {
        'date': date.toIso8601String(),
        'action': action,
        'price': price,
        'subscriptionType': subscriptionType,
      };
}

class Member {
  final String id;
  final String firstName;
  final String lastName;
  final String phone;
  final String? email;
  final DateTime? birthDate;
  final String? gender;
  final String? bloodType;
  final num height;
  final num weight;
  final bool chronicDisease;
  final String subscriptionType;
  final String? groupName;
  final num price;
  final DateTime? paymentDate;
  final String? paymentPeriod;
  final DateTime subscriptionStart;
  final DateTime subscriptionEnd;
  final String status;
  final bool isPaid;
  final String? notes;
  final List<SubscriptionEvent> history;
  final DateTime updatedAt;

  Member({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.phone,
    this.email,
    this.birthDate,
    this.gender,
    this.bloodType,
    this.height = 0,
    this.weight = 0,
    this.chronicDisease = false,
    this.subscriptionType = 'monthly',
    this.groupName,
    this.price = 0,
    this.paymentDate,
    this.paymentPeriod,
    required this.subscriptionStart,
    required this.subscriptionEnd,
    this.status = 'active',
    this.isPaid = false,
    this.notes,
    this.history = const [],
    DateTime? updatedAt,
  }) : updatedAt = updatedAt ?? DateTime.now();

  String get fullName => '$firstName $lastName'.trim();

  int get daysRemaining => subscriptionEnd.difference(DateTime.now()).inDays;

  bool get isExpired => daysRemaining < 0 || status == 'expired';
  bool get expiringSoon => !isExpired && daysRemaining <= 7;
  bool get isActive => !isExpired && status != 'suspended';

  int get durationDays => subscriptionType == 'yearly'
      ? 365
      : subscriptionType == 'quarterly'
          ? 90
          : 30;

  bool hasBirthdayToday() {
    final b = birthDate;
    if (b == null) return false;
    final now = DateTime.now();
    return b.month == now.month && b.day == now.day;
  }

  factory Member.fromJson(Map<String, dynamic> j) {
    String pick(List<String> keys) {
      for (final k in keys) {
        final v = j[k];
        if (v != null) return v.toString();
      }
      return '';
    }

    final history = <SubscriptionEvent>[];
    final raw = j['subscription_history'] ?? j['subscriptionHistory'];
    if (raw is List) {
      for (final e in raw) {
        if (e is Map) {
          history.add(SubscriptionEvent.fromJson(Map<String, dynamic>.from(e)));
        }
      }
    }

    final end =
        _date(pick(['subscription_end', 'subscriptionEnd', 'endDate'])) ??
            DateTime.now().add(const Duration(days: 30));

    return Member(
      id: pick(['id', '_id']),
      firstName: pick(['first_name', 'firstName']),
      lastName: pick(['last_name', 'lastName']),
      phone: pick(['phone', 'phone_number']),
      email: j['email']?.toString(),
      birthDate: _date(j['birth_date'] ?? j['birthDate']),
      gender: j['gender']?.toString(),
      bloodType: (j['blood_type'] ?? j['bloodType'])?.toString(),
      height: _num(j['height']),
      weight: _num(j['weight']),
      chronicDisease: _bool(j['chronic_disease'] ?? j['chronicDisease']),
      subscriptionType:
          (j['subscription_type'] ?? j['subscriptionType'] ?? 'monthly')
              .toString(),
      groupName: (j['group_name'] ?? j['group'] ?? j['groupName'])?.toString(),
      price: _num(j['price']),
      paymentDate: _date(j['payment_date'] ?? j['paymentDate']),
      paymentPeriod: (j['payment_period'] ?? j['paymentPeriod'])?.toString(),
      subscriptionStart: _date(
              pick(['subscription_start', 'subscriptionStart', 'startDate'])) ??
          DateTime.now(),
      subscriptionEnd: end,
      status: (j['status'] ?? 'active').toString(),
      isPaid: _bool(j['is_paid'] ?? j['isPaid'] ?? j['paid']),
      notes: j['notes']?.toString(),
      history: history,
      updatedAt: _date(j['updated_at'] ?? j['updatedAt']) ?? DateTime.now(),
    );
  }

  /// Snake-case payload matching supabase/schema.sql.
  Map<String, dynamic> toMap() => {
        'first_name': firstName,
        'last_name': lastName,
        'phone': phone,
        'email': email,
        'birth_date': birthDate?.toIso8601String().substring(0, 10),
        'gender': gender,
        'blood_type': bloodType,
        'height': height,
        'weight': weight,
        'chronic_disease': chronicDisease,
        'subscription_type': subscriptionType,
        'group_name': groupName,
        'price': price,
        'payment_date': paymentDate?.toIso8601String().substring(0, 10),
        'payment_period': paymentPeriod,
        'subscription_start':
            subscriptionStart.toIso8601String().substring(0, 10),
        'subscription_end': subscriptionEnd.toIso8601String().substring(0, 10),
        'status': status,
        'is_paid': isPaid,
        'notes': notes,
        'subscription_history': history.map((e) => e.toJson()).toList(),
        'updated_at': DateTime.now().toIso8601String(),
      };

  Member copyWith({
    String? firstName,
    String? lastName,
    String? phone,
    String? email,
    DateTime? birthDate,
    String? gender,
    String? bloodType,
    num? height,
    num? weight,
    bool? chronicDisease,
    String? subscriptionType,
    String? groupName,
    String? status,
    bool? isPaid,
    num? price,
    DateTime? paymentDate,
    DateTime? subscriptionStart,
    DateTime? subscriptionEnd,
    String? paymentPeriod,
    String? notes,
    List<SubscriptionEvent>? history,
  }) =>
      Member(
        id: id,
        firstName: firstName ?? this.firstName,
        lastName: lastName ?? this.lastName,
        phone: phone ?? this.phone,
        email: email ?? this.email,
        birthDate: birthDate ?? this.birthDate,
        gender: gender ?? this.gender,
        bloodType: bloodType ?? this.bloodType,
        height: height ?? this.height,
        weight: weight ?? this.weight,
        chronicDisease: chronicDisease ?? this.chronicDisease,
        subscriptionType: subscriptionType ?? this.subscriptionType,
        groupName: groupName ?? this.groupName,
        price: price ?? this.price,
        paymentDate: paymentDate ?? this.paymentDate,
        paymentPeriod: paymentPeriod ?? this.paymentPeriod,
        subscriptionStart: subscriptionStart ?? this.subscriptionStart,
        subscriptionEnd: subscriptionEnd ?? this.subscriptionEnd,
        status: status ?? this.status,
        isPaid: isPaid ?? this.isPaid,
        notes: notes ?? this.notes,
        history: history ?? this.history,
        updatedAt: DateTime.now(),
      );
}

class Payment {
  final String id;
  final String memberId;
  final num amount;
  final DateTime paidAt;
  final String? method;
  final String? note;

  Payment({
    required this.id,
    required this.memberId,
    required this.amount,
    DateTime? paidAt,
    this.method,
    this.note,
  }) : paidAt = paidAt ?? DateTime.now();

  factory Payment.fromJson(Map<String, dynamic> j) => Payment(
        id: (j['id'] ?? '').toString(),
        memberId: (j['member_id'] ?? j['memberId'] ?? '').toString(),
        amount: _num(j['amount']),
        paidAt: _date(j['paid_at'] ?? j['paidAt']) ?? DateTime.now(),
        method: j['method']?.toString(),
        note: j['note']?.toString(),
      );

  Map<String, dynamic> toMap() => {
        'member_id': memberId,
        'amount': amount,
        'paid_at': paidAt.toIso8601String(),
        'method': method ?? 'cash',
        'note': note,
      };
}

class AttendanceRecord {
  final String id;
  final String memberId;
  final DateTime checkedAt;
  final String? note;

  AttendanceRecord({
    required this.id,
    required this.memberId,
    DateTime? checkedAt,
    this.note,
  }) : checkedAt = checkedAt ?? DateTime.now();

  factory AttendanceRecord.fromJson(Map<String, dynamic> j) => AttendanceRecord(
        id: (j['id'] ?? '').toString(),
        memberId: (j['member_id'] ?? j['memberId'] ?? '').toString(),
        checkedAt: _date(j['checked_at'] ?? j['checkedAt']) ?? DateTime.now(),
        note: j['note']?.toString(),
      );

  Map<String, dynamic> toMap() => {
        'member_id': memberId,
        'checked_at': checkedAt.toIso8601String(),
        'note': note,
      };
}

class WeightEntry {
  final String id;
  final String memberId;
  final num weight;
  final DateTime recordedAt;
  final String? note;

  WeightEntry({
    required this.id,
    required this.memberId,
    required this.weight,
    DateTime? recordedAt,
    this.note,
  }) : recordedAt = recordedAt ?? DateTime.now();

  factory WeightEntry.fromJson(Map<String, dynamic> j) => WeightEntry(
        id: (j['id'] ?? '').toString(),
        memberId: (j['member_id'] ?? j['memberId'] ?? '').toString(),
        weight: _num(j['weight']),
        recordedAt:
            _date(j['recorded_at'] ?? j['recordedAt']) ?? DateTime.now(),
        note: j['note']?.toString(),
      );

  Map<String, dynamic> toMap() => {
        'member_id': memberId,
        'weight': weight,
        'recorded_at': recordedAt.toIso8601String(),
        'note': note,
      };
}

class DashboardStats {
  final num monthlyRevenue;
  final num todayRevenue;
  final int total;
  final int active;
  final int expiringSoon;
  final int expired;
  final int newThisMonth;
  final int attendanceToday;
  final List<Member> recent;
  final List<Member> expiring;
  final List<Member> expiredList;
  final List<Member> latePayers;
  final List<Member> birthdays;
  final List<Member> presentToday;
  final List<Payment> recentPayments;
  final Map<String, num> revenueByDay;

  DashboardStats({
    this.monthlyRevenue = 0,
    this.todayRevenue = 0,
    this.total = 0,
    this.active = 0,
    this.expiringSoon = 0,
    this.expired = 0,
    this.newThisMonth = 0,
    this.attendanceToday = 0,
    this.recent = const [],
    this.expiring = const [],
    this.expiredList = const [],
    this.latePayers = const [],
    this.birthdays = const [],
    this.presentToday = const [],
    this.recentPayments = const [],
    this.revenueByDay = const {},
  });
}

String money(num v) {
  final f = NumberFormat.decimalPattern('fr');
  return '${f.format(v)} DA';
}
