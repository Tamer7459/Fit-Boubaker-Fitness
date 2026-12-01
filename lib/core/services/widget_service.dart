import 'package:home_widget/home_widget.dart';

import '../data/models.dart';

/// Pushes dashboard data to the iOS-style Android home-screen widget.
class WidgetService {
  static const _provider = 'FitWidgetProvider';

  static Future<void> push(DashboardStats d) async {
    try {
      await HomeWidget.saveWidgetData<String>(
          'revenue', money(d.monthlyRevenue));
      await HomeWidget.saveWidgetData<String>(
          'todayRevenue', money(d.todayRevenue));
      await HomeWidget.saveWidgetData<int>('active', d.active);
      await HomeWidget.saveWidgetData<int>('expiring', d.expiringSoon);
      await HomeWidget.saveWidgetData<int>('expired', d.expired);
      await HomeWidget.saveWidgetData<int>('attendance', d.attendanceToday);
      await HomeWidget.saveWidgetData<int>('late', d.latePayers.length);
      await HomeWidget.saveWidgetData<String>(
        'expiringNames',
        d.expiring.take(4).map((m) => m.fullName).join(' • '),
      );
      await HomeWidget.saveWidgetData<String>(
        'birthdayNames',
        d.birthdays.take(3).map((m) => m.fullName).join(' • '),
      );
      await HomeWidget.updateWidget(name: _provider, androidName: _provider);
    } catch (_) {
      // Widget not placed on the home screen yet — silently ignore.
    }
  }
}
