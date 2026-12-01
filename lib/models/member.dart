class Member {
  final String id;
  final String firstName, lastName, phone;
  final String? bloodType, group, status;
  final String? subStart, subEnd, subType;
  final num price;
  final bool paid;

  Member({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.phone,
    this.bloodType,
    this.group,
    this.status,
    this.subStart,
    this.subEnd,
    this.subType,
    this.price = 0,
    this.paid = false,
  });

  String get fullName => '$firstName $lastName'.trim();

  factory Member.fromJson(Map<String, dynamic> j) {
    final sub =
        (j['subscription'] is Map) ? j['subscription'] as Map : const {};
    String? pick(List<String> keys) {
      for (final k in keys) {
        final v = j[k] ?? sub[k];
        if (v != null) return v.toString();
      }
      return null;
    }

    return Member(
      id: (j['_id'] ?? j['id'] ?? '').toString(),
      firstName: (j['firstName'] ?? '').toString(),
      lastName: (j['lastName'] ?? '').toString(),
      phone: (j['phone'] ?? '').toString(),
      bloodType: j['bloodType']?.toString(),
      group: j['group']?.toString(),
      status: j['status']?.toString(),
      subStart: pick(['subscriptionStart', 'startDate']),
      subEnd: pick(['subscriptionEnd', 'endDate']),
      subType: pick(['subscriptionType', 'type']),
      price: num.tryParse(pick(['price', 'amount']) ?? '') ?? 0,
      paid: (j['isPaid'] ?? j['paid'] ?? sub['isPaid'] ?? false) == true,
    );
  }
}
