import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_starter/features/notifications/domain/entities/app_notification.dart';
import 'package:flutter_starter/features/notifications/domain/entities/notification_page.dart';
import 'package:flutter_starter/features/notifications/domain/repositories/notification_repository.dart';
import 'package:flutter_starter/features/notifications/presentation/controllers/notification_controller.dart';
import 'package:flutter_starter/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('renders empty notification state', (tester) async {
    await tester.pumpWidget(_subject(_UiRepository(const [])));
    await tester.pump();
    await tester.pump();
    expect(find.text('No notifications yet.'), findsOneWidget);
  });

  testWidgets('renders unread distinction and marks one and all read', (
    tester,
  ) async {
    final repository = _UiRepository([
      _item('one', false),
      _item('two', false),
      _item('three', true),
    ]);
    await tester.pumpWidget(_subject(repository));
    await tester.pump();
    await tester.pump();

    expect(find.text('Title one'), findsOneWidget);
    expect(find.byIcon(Icons.circle), findsNWidgets(2));
    expect(find.byIcon(Icons.circle_outlined), findsOneWidget);

    await tester.tap(find.text('Title one'));
    await tester.pump();
    expect(repository.marked, 'one');

    await tester.tap(find.text('Mark all read'));
    await tester.pump();
    expect(repository.markedAll, isTrue);
  });

  testWidgets('renders both security event types through the generic UI', (
    tester,
  ) async {
    final repository = _UiRepository([
      AppNotification(
        id: 'login',
        type: 'new_login',
        title: 'New Login',
        body: 'A new login to your account was detected.',
        data: const {'route': '/notifications', 'event': 'new_login'},
        isRead: false,
        createdAt: DateTime.now(),
      ),
      AppNotification(
        id: 'password',
        type: 'password_changed',
        title: 'Password Changed',
        body: 'Your account password was changed successfully.',
        data: const {'route': '/notifications', 'event': 'password_changed'},
        isRead: false,
        createdAt: DateTime.now(),
      ),
    ]);

    await tester.pumpWidget(_subject(repository));
    await tester.pump();
    await tester.pump();

    expect(find.text('New Login'), findsOneWidget);
    expect(
      find.text('A new login to your account was detected.\nJust now'),
      findsOneWidget,
    );
    expect(find.text('Password Changed'), findsOneWidget);
    expect(
      find.text('Your account password was changed successfully.\nJust now'),
      findsOneWidget,
    );

    await tester.tap(find.text('New Login'));
    await tester.pump();
    expect(repository.marked, 'login');
  });
}

Widget _subject(NotificationRepository repository) => ChangeNotifierProvider(
  create: (_) => NotificationController(repository),
  child: const MaterialApp(home: NotificationsScreen()),
);

AppNotification _item(String id, bool read) => AppNotification(
  id: id,
  type: 'general',
  title: 'Title $id',
  body: 'Body',
  data: const {},
  isRead: read,
  createdAt: DateTime.now(),
);

class _UiRepository implements NotificationRepository {
  _UiRepository(this.items)
    : unread = items.where((item) => !item.isRead).length;
  final List<AppNotification> items;
  int unread;
  String? marked;
  bool markedAll = false;
  @override
  Future<NotificationPage> getNotifications({
    int page = 1,
    int perPage = 20,
  }) async => NotificationPage(
    items: items,
    currentPage: 1,
    lastPage: 1,
    perPage: 20,
    total: items.length,
  );
  @override
  Future<int> getUnreadCount() async => unread;
  @override
  Future<AppNotification> markAsRead(String id) async {
    marked = id;
    unread = unread > 0 ? unread - 1 : 0;
    return items
        .firstWhere((item) => item.id == id)
        .copyWith(isRead: true, readAt: DateTime.now());
  }

  @override
  Future<void> markAllAsRead() async {
    markedAll = true;
    unread = 0;
  }

  @override
  Future<void> registerDeviceToken({
    required String token,
    required String platform,
    String? deviceName,
  }) async {}
  @override
  Future<void> removeDeviceToken(String token) async {}
}
