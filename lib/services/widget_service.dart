import 'package:home_widget/home_widget.dart';
import '../models/countdown_event.dart';

class WidgetService {
  static const String appGroupId = 'group.com.antigravity.countdown'; // Only needed for iOS
  static const String androidWidgetName = 'CountdownWidget';

  Future<void> updateWidget(CountdownEvent event) async {
    await HomeWidget.saveWidgetData<String>('widget_title', event.name);
    await HomeWidget.saveWidgetData<String>('widget_countdown', event.remainingString);
    await HomeWidget.saveWidgetData<String>('widget_date', _formatDate(event.targetDate));
    await HomeWidget.updateWidget(
      name: androidWidgetName,
      iOSName: 'CountdownWidget',
    );
  }

  String _formatDate(DateTime date) {
    // Simple formatter to avoid excessive dependencies inside simple service
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }
}

extension on CountdownEvent {
  String get remainingString {
     // Simplified logic duplicating model logic for standalone utility if needed, 
     // but ideally should be consistent. Reusing the 'remaining' getter logic manually here for stringiness.
     final now = DateTime.now();
     final difference = targetDate.difference(now);
     if (difference.isNegative && !isYearlyRepeat) return 'Now!';
     
     final days = difference.inDays;
     return '$days day${days == 1 ? '' : 's'}'; 
  }
}
