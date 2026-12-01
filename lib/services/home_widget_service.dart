import '../core/data/models.dart';
import '../core/services/widget_service.dart';

/// Backwards-compatible alias for the early phase-1 import path.
class HomeWidgetService {
  static Future<void> push(DashboardStats stats) => WidgetService.push(stats);
}
