import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/data/models.dart';
import '../../core/data/repository.dart';
import '../../core/l10n/settings_controller.dart';

class MemberActions {
  static Future<bool> _confirm(
    BuildContext c,
    String title,
    String name,
  ) async =>
      await showDialog<bool>(
        context: c,
        builder: (d) => AlertDialog(
          title: Text(title),
          content: Text(name),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(d, false),
                child: Text(c.t('cancel'))),
            FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size(96, 44)),
              onPressed: () => Navigator.pop(d, true),
              child: Text(c.t('confirm')),
            ),
          ],
        ),
      ) ??
      false;

  static Future<bool> _run(
    BuildContext c,
    String okKey,
    Future<void> Function(Repository repo) action,
    String name,
    String title,
  ) async {
    final repo = c.read<Repository>();
    if (!await _confirm(c, title, name)) return false;
    try {
      await action(repo);
      if (c.mounted) {
        ScaffoldMessenger.of(c)
            .showSnackBar(SnackBar(content: Text(c.t(okKey))));
      }
      return true;
    } catch (e) {
      if (c.mounted) {
        ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text('$e')));
      }
      return false;
    }
  }

  static Future<bool> pay(BuildContext c, Member m) => _run(
        c,
        'paymentDone',
        (r) => r.recordPayment(m),
        m.fullName,
        c.t('recordPayment'),
      );

  static Future<bool> renew(BuildContext c, Member m) => _run(
        c,
        'renewDone',
        (r) => r.renewMember(m),
        m.fullName,
        c.t('renew'),
      );

  static Future<bool> cancel(BuildContext c, Member m) => _run(
        c,
        'cancelSub',
        (r) => r.cancelMember(m),
        m.fullName,
        c.t('cancelSub'),
      );

  static Future<bool> delete(BuildContext c, Member m) => _run(
        c,
        'deleteMember',
        (r) => r.deleteMember(m.id),
        m.fullName,
        c.t('deleteMember'),
      );

  static Future<bool> attendance(BuildContext c, Member m) => _run(
        c,
        'markAttendance',
        (r) => r.markAttendance(m.id),
        m.fullName,
        c.t('markAttendance'),
      );
}
