import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config.dart';
import 'local_db.dart';
import 'models.dart';

/// Single source of truth for app data.
///
/// All reads come from the local SQLite cache so the UI works offline.
/// All writes update the cache first, are queued, then pushed to Supabase.
/// Conflicts are resolved last-write-wins using `updated_at`.
class Repository extends ChangeNotifier {
  Repository._();
  static final Repository instance = Repository._();

  final changes = ValueNotifier<int>(0);
  final pendingCount = ValueNotifier<int>(0);
  final syncingNotifier = ValueNotifier<bool>(false);
  final onlineNotifier = ValueNotifier<bool>(true);

  String? lastError;
  bool _syncing = false;

  SupabaseClient get _client => Supabase.instance.client;
  bool get signedIn =>
      AppConfig.hasFirebase && FirebaseAuth.instance.currentUser != null;
  String? get userId =>
      AppConfig.hasFirebase ? FirebaseAuth.instance.currentUser?.uid : null;

  /// Notifies both the [changes] listeners and `context.watch<Repository>()`.
  void _bump() {
    changes.value++;
    notifyListeners();
  }

  Future<void> init() async {
    await LocalDb.instance.ready;
    await refreshConnectivity();
    pendingCount.value = await LocalDb.instance.pendingCount();
  }

  Future<bool> refreshConnectivity() async {
    try {
      final results = await Connectivity().checkConnectivity();
      final online = !results.every((r) => r == ConnectivityResult.none);
      onlineNotifier.value = online;
      return online;
    } catch (_) {
      return true;
    }
  }

  Future<void> signIn({required String email, required String password}) async {
    await FirebaseAuth.instance.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    await onSignedIn();
  }

  /// Call after any successful Firebase sign-in (email, Google).
  Future<void> onSignedIn() async {
    // Firebase Cloud Functions that add the `role: authenticated` claim can be
    // asynchronous. Force-refresh so Supabase receives a token with the claim
    // on the very first sync after sign-in.
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser != null) {
      try {
        await currentUser.getIdToken(true);
      } catch (_) {}
    }
    await sync(force: true);
  }

  Future<void> signOut() async {
    // Best effort: push anything still pending before leaving.
    try {
      await sync(force: true);
    } catch (_) {}
    try {
      await GoogleSignIn.instance.signOut();
    } catch (_) {}
    await FirebaseAuth.instance.signOut();
    // Keep the local cache and queued writes so the data is still available
    // after logging back in (even if the device is offline).
    _bump();
    pendingCount.value = await LocalDb.instance.pendingCount();
  }

  // ---------------------------------------------------------------- sync

  Future<void> sync({bool force = false}) async {
    if (_syncing || !signedIn) return;
    await refreshConnectivity();
    if (!force && !onlineNotifier.value) {
      pendingCount.value = await LocalDb.instance.pendingCount();
      notifyListeners();
      return;
    }
    _syncing = true;
    syncingNotifier.value = true;
    try {
      final ops = await LocalDb.instance.pending();
      for (final op in ops) {
        final table = op['table_name'] as String;
        final operation = op['operation'] as String;
        final id = op['row_id'] as String;
        if (operation == 'delete') {
          await _client.from(table).delete().eq('id', id);
        } else {
          final raw = op['payload'] as String?;
          if (raw == null) {
            await LocalDb.instance.dequeue(op['id'] as int);
            continue;
          }
          final payload = Map<String, dynamic>.from(jsonDecode(raw) as Map);

          // Last-write-wins: only tables that carry `updated_at` participate.
          // Append-only tables (payments / attendance / weight) are skipped.
          if (operation == 'update' &&
              LocalDb.tableMembers == table &&
              payload['updated_at'] != null) {
            final serverRow = await _client
                .from(table)
                .select('updated_at')
                .eq('id', id)
                .maybeSingle();
            final serverTime = serverRow == null
                ? null
                : DateTime.tryParse(serverRow['updated_at']?.toString() ?? '');
            final localTime =
                DateTime.tryParse(payload['updated_at'].toString());
            if (serverTime != null &&
                localTime != null &&
                serverTime.isAfter(localTime)) {
              // Server is newer → drop the local edit; the refresh below will
              // overwrite the cache with the winning server row.
              await LocalDb.instance.dequeue(op['id'] as int);
              continue;
            }
          }
          await _client.from(table).upsert(payload);
        }
        await LocalDb.instance.dequeue(op['id'] as int);
      }

      for (final table in LocalDb.allTables) {
        final rows = await _client.from(table).select();
        final serverRows =
            rows.map((r) => Map<String, dynamic>.from(r as Map)).toList();
        final localRows = await LocalDb.instance.rows(table);
        if (serverRows.isEmpty && localRows.isNotEmpty) {
          // The cloud is still empty (first sync / new project): keep the
          // local data and upload it instead of wiping it.
          for (final row in localRows) {
            try {
              await _client.from(table).upsert(row);
            } catch (_) {}
          }
          continue;
        }
        await LocalDb.instance.replaceAll(table, serverRows);
      }
      lastError = null;
    } catch (e) {
      lastError = e.toString();
      if (AppConfig.verboseLogs) debugPrint('Sync failed: $e');
    } finally {
      _syncing = false;
      syncingNotifier.value = false;
      pendingCount.value = await LocalDb.instance.pendingCount();
      _bump();
    }
  }

  // ---------------------------------------------------------------- reads

  Future<List<Member>> members() async {
    final rows = await LocalDb.instance.rows(LocalDb.tableMembers);
    final list = rows.map(Member.fromJson).toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return list;
  }

  Future<Member?> member(String id) async {
    final rows = await LocalDb.instance.rows(LocalDb.tableMembers);
    for (final r in rows) {
      if ((r['id'] ?? '').toString() == id) return Member.fromJson(r);
    }
    return null;
  }

  Future<List<Payment>> payments() async {
    final rows = await LocalDb.instance.rows(LocalDb.tablePayments);
    return rows.map(Payment.fromJson).toList()
      ..sort((a, b) => b.paidAt.compareTo(a.paidAt));
  }

  Future<List<AttendanceRecord>> attendance() async {
    final rows = await LocalDb.instance.rows(LocalDb.tableAttendance);
    return rows.map(AttendanceRecord.fromJson).toList()
      ..sort((a, b) => b.checkedAt.compareTo(a.checkedAt));
  }

  Future<List<WeightEntry>> weights() async {
    final rows = await LocalDb.instance.rows(LocalDb.tableWeight);
    return rows.map(WeightEntry.fromJson).toList()
      ..sort((a, b) => b.recordedAt.compareTo(a.recordedAt));
  }

  Future<List<Payment>> paymentsFor(String memberId) async =>
      (await payments()).where((p) => p.memberId == memberId).toList();

  Future<List<AttendanceRecord>> attendanceFor(String memberId) async =>
      (await attendance()).where((a) => a.memberId == memberId).toList();

  Future<List<WeightEntry>> weightsFor(String memberId) async =>
      (await weights()).where((w) => w.memberId == memberId).toList();

  // ---------------------------------------------------------------- writes

  Future<void> _write(String table, Map<String, dynamic> row,
      {String operation = 'update'}) async {
    await LocalDb.instance.upsert(table, row);
    await LocalDb.instance.enqueue(table, operation, row['id'] as String, row);
    _bump();
    pendingCount.value = await LocalDb.instance.pendingCount();
    unawaited(sync());
  }

  Future<String> addMember({
    required String firstName,
    required String lastName,
    required String phone,
    required DateTime subscriptionEnd,
    String? email,
    String? bloodType,
    String? groupName,
    String subscriptionType = 'monthly',
    num price = 0,
  }) async {
    final id = _uuid();
    final now = DateTime.now();
    final row = {
      'id': id,
      'first_name': firstName.trim(),
      'last_name': lastName.trim(),
      'phone': phone.trim(),
      'email': email,
      'blood_type': bloodType,
      'group_name': groupName,
      'subscription_type': subscriptionType,
      'price': price,
      'subscription_start': now.toIso8601String().substring(0, 10),
      'subscription_end': subscriptionEnd.toIso8601String().substring(0, 10),
      'status': 'active',
      'is_paid': false,
      'subscription_history': [
        SubscriptionEvent(
          date: now,
          action: 'created',
          price: price,
          subscriptionType: subscriptionType,
        ).toJson(),
      ],
      'updated_at': now.toIso8601String(),
    };
    await _write(LocalDb.tableMembers, row, operation: 'insert');
    return id;
  }

  Future<void> updateMember(Member m) async =>
      _write(LocalDb.tableMembers, {'id': m.id, ...m.toMap()});

  Future<void> deleteMember(String id) async {
    // حذف سجلات حضور هذا العضو فقط محلياً، وترك الباقي.
    // (Supabase يحذف سجلات الحضور المرتبطة على الخادم تلقائياً عبر on delete cascade.)
    final att = await LocalDb.instance.rows(LocalDb.tableAttendance);
    for (final r in att) {
      if ((r['member_id'] ?? r['memberId'] ?? '').toString() == id) {
        final attId = r['id'].toString();
        await LocalDb.instance.remove(LocalDb.tableAttendance, attId);
        await LocalDb.instance
            .enqueue(LocalDb.tableAttendance, 'delete', attId, null);
      }
    }
    await LocalDb.instance.remove(LocalDb.tableMembers, id);
    await LocalDb.instance.enqueue(LocalDb.tableMembers, 'delete', id, null);
    _bump();
    pendingCount.value = await LocalDb.instance.pendingCount();
    unawaited(sync());
  }

  Future<void> recordPayment(Member m,
      {num? amount, String method = 'cash'}) async {
    final now = DateTime.now();
    final payment = Payment(
      id: _uuid(),
      memberId: m.id,
      amount: amount ?? m.price,
      paidAt: now,
      method: method,
    );
    await _write(LocalDb.tablePayments, {'id': payment.id, ...payment.toMap()},
        operation: 'insert');

    final period = now.day <= 10
        ? 'beginning'
        : now.day <= 20
            ? 'middle'
            : 'end';
    final updated = m.copyWith(
      isPaid: true,
      paymentDate: now,
      paymentPeriod: period,
      history: [
        ...m.history,
        SubscriptionEvent(
          date: now,
          action: 'payment',
          price: payment.amount,
          subscriptionType: m.subscriptionType,
        ),
      ],
    );
    await updateMember(updated);
  }

  Future<void> renewMember(Member m, {int? days}) async {
    final now = DateTime.now();
    final start = now.day > m.subscriptionStart.day
        ? DateTime(now.year, now.month + 1, m.subscriptionStart.day)
        : now;
    final end = DateTime(
      start.year,
      start.month + (days ?? m.durationDays) ~/ 30,
      start.day,
    );
    final updated = m.copyWith(
      subscriptionStart: start,
      subscriptionEnd: end,
      status: 'active',
      history: [
        ...m.history,
        SubscriptionEvent(
          date: now,
          action: 'renewed',
          price: m.price,
          subscriptionType: m.subscriptionType,
        ),
      ],
    );
    await updateMember(updated);
  }

  Future<void> cancelMember(Member m) async {
    final updated = m.copyWith(
      status: 'suspended',
      history: [
        ...m.history,
        SubscriptionEvent(
          date: DateTime.now(),
          action: 'cancelled',
          price: 0,
          subscriptionType: m.subscriptionType,
        ),
      ],
    );
    await updateMember(updated);
  }

  Future<void> markAttendance(String memberId, {String? note}) async {
    final record = AttendanceRecord(
      id: _uuid(),
      memberId: memberId,
      checkedAt: DateTime.now(),
      note: note,
    );
    await _write(
      LocalDb.tableAttendance,
      {'id': record.id, ...record.toMap()},
      operation: 'insert',
    );
  }

  /// إلغاء سجل حضور (عند الخطأ مثلاً) وتقليل عدد الحضور.
  Future<void> removeAttendance(String id) async {
    await LocalDb.instance.remove(LocalDb.tableAttendance, id);
    await LocalDb.instance.enqueue(LocalDb.tableAttendance, 'delete', id, null);
    _bump();
    pendingCount.value = await LocalDb.instance.pendingCount();
    unawaited(sync());
  }

  Future<void> addWeight(String memberId, num weight, {String? note}) async {
    final entry = WeightEntry(
      id: _uuid(),
      memberId: memberId,
      weight: weight,
      recordedAt: DateTime.now(),
      note: note,
    );
    await _write(
      LocalDb.tableWeight,
      {'id': entry.id, ...entry.toMap()},
      operation: 'insert',
    );
    final m = await member(memberId);
    if (m != null) await updateMember(m.copyWith(weight: weight));
  }

  Future<void> registerDeviceToken(String token) async {
    if (!signedIn) return;
    try {
      await _client.from(LocalDb.tableTokens).upsert({
        'token': token,
        'user_id': userId,
        'platform': kIsWeb ? 'web' : 'android',
        'updated_at': DateTime.now().toIso8601String(),
      }, onConflict: 'token');
    } catch (_) {
      // Push is best-effort.
    }
  }

  /// Ask the Supabase Edge Function to fan out an FCM notification to every
  /// registered device. Requires the `send-push` function to be deployed.
  Future<Map<String, dynamic>> sendPush({
    required String title,
    required String body,
    Map<String, String>? data,
  }) async {
    if (!signedIn) throw StateError('يجب تسجيل الدخول أولاً');
    final result = await _client.functions.invoke(
      'send-push',
      body: {
        'title': title,
        'body': body,
        if (data != null) 'data': data,
      },
    );
    final value = result.data;
    if (value is Map) return Map<String, dynamic>.from(value);
    return {'ok': true};
  }

  // ---------------------------------------------------------------- stats

  Future<DashboardStats> dashboard() async {
    final all = await members();
    final pays = await payments();
    final visits = await attendance();
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    final startOfDay = DateTime(now.year, now.month, now.day);

    final active = all.where((m) => m.isActive).toList();
    final expiring = active.where((m) => m.expiringSoon).toList()
      ..sort((a, b) => a.subscriptionEnd.compareTo(b.subscriptionEnd));
    final expired = all.where((m) => m.isExpired).toList();
    final late = active.where((m) => _isLate(m)).toList()
      ..sort((a, b) => (a.paymentDate ?? a.subscriptionStart)
          .compareTo(b.paymentDate ?? b.subscriptionStart));
    final birthdays = all.where((m) => m.hasBirthdayToday()).toList();
    final todayVisits =
        visits.where((a) => !a.checkedAt.isBefore(startOfDay)).toList();
    final presentIds = todayVisits.map((a) => a.memberId).toSet();
    final presentToday = all.where((m) => presentIds.contains(m.id)).toList();

    final activeIds = active.map((m) => m.id).toSet();

    final monthPays =
        pays.where((p) =>
            !p.paidAt.isBefore(startOfMonth) && activeIds.contains(p.memberId))
        .toList();
    final todayPays =
        pays.where((p) =>
            !p.paidAt.isBefore(startOfDay) && activeIds.contains(p.memberId))
        .toList();
    final byDay = <String, num>{};
    for (final p in monthPays) {
      final key = '${p.paidAt.day}';
      byDay[key] = (byDay[key] ?? 0) + p.amount;
    }

    return DashboardStats(
      monthlyRevenue: monthPays.fold(0, (s, p) => s + p.amount),
      todayRevenue: todayPays.fold(0, (s, p) => s + p.amount),
      total: all.length,
      active: active.length,
      expiringSoon: expiring.length,
      expired: expired.length,
      newThisMonth: all
          .where((m) =>
              m.subscriptionStart.isAfter(startOfMonth) ||
              m.subscriptionStart.isAtSameMomentAs(startOfMonth))
          .length,
      attendanceToday: todayVisits.length,
      presentToday: presentToday,
      recent: all.take(5).toList(),
      expiring: expiring.take(8).toList(),
      expiredList: expired.take(12).toList(),
      latePayers: late,
      birthdays: birthdays,
      recentPayments: pays.take(8).toList(),
      revenueByDay: byDay,
    );
  }

  bool _isLate(Member m) {
    final reference = m.paymentDate ?? m.subscriptionStart;
    final expectedCycle = m.subscriptionType == 'yearly'
        ? 365
        : m.subscriptionType == 'quarterly'
            ? 90
            : 30;
    return DateTime.now().difference(reference).inDays > expectedCycle;
  }

  static String _uuid() {
    final r = Random();
    String hex(int len) => List.generate(
          len,
          (_) => r.nextInt(16).toRadixString(16),
        ).join();
    return '${hex(8)}-${hex(4)}-4${hex(3)}-${(8 + r.nextInt(4)).toRadixString(16)}${hex(3)}-${hex(12)}';
  }
}
