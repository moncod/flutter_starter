import 'app_notification.dart';

class NotificationPage {
  const NotificationPage({
    required this.items,
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.total,
  });

  final List<AppNotification> items;
  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;
}
