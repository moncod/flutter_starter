import '../../domain/entities/app_notification.dart';

class NotificationModel {
  const NotificationModel._();

  static AppNotification fromJson(Map<String, dynamic> json) => AppNotification(
    id: json['id'] as String,
    type: json['type'] as String? ?? 'general',
    title: json['title'] as String? ?? '',
    body: json['body'] as String? ?? '',
    data: json['data'] is Map
        ? Map<String, dynamic>.from(json['data'] as Map)
        : const {},
    isRead: json['is_read'] == true,
    readAt: DateTime.tryParse(json['read_at'] as String? ?? ''),
    createdAt:
        DateTime.tryParse(json['created_at'] as String? ?? '') ??
        DateTime.fromMillisecondsSinceEpoch(0),
  );
}
