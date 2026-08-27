import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_starter/core/errors/app_error.dart';
import 'package:flutter_starter/features/notifications/domain/entities/app_notification.dart';
import 'package:flutter_starter/features/notifications/domain/entities/notification_page.dart';
import 'package:flutter_starter/features/notifications/domain/repositories/notification_repository.dart';
import 'package:flutter_starter/features/notifications/presentation/controllers/notification_controller.dart';

void main() {
  test(
    'loads notifications, pagination, and authoritative unread count',
    () async {
      final repository = _FakeNotificationRepository(
        pages: {
          1: NotificationPage(
            items: [_notification('one')],
            currentPage: 1,
            lastPage: 2,
            perPage: 20,
            total: 2,
          ),
          2: NotificationPage(
            items: [_notification('two')],
            currentPage: 2,
            lastPage: 2,
            perPage: 20,
            total: 2,
          ),
        },
        unread: 2,
      );
      final controller = NotificationController(repository);

      await controller.loadNotifications();
      expect(controller.notifications.map((item) => item.id), ['one']);
      expect(controller.unreadCount.value, 2);
      expect(controller.hasMore, isTrue);

      await controller.loadNotifications();
      expect(controller.notifications.map((item) => item.id), ['one', 'two']);
      expect(controller.hasMore, isFalse);
    },
  );

  test('supports empty and error states', () async {
    final empty = NotificationController(_FakeNotificationRepository());
    await empty.loadNotifications();
    expect(empty.notifications, isEmpty);
    expect(empty.errorMessage.value, isNull);

    final failed = NotificationController(
      _FakeNotificationRepository(
        error: const AppError(
          AppErrorType.network,
          'Unable to reach the server.',
        ),
      ),
    );
    await failed.loadNotifications();
    expect(failed.errorMessage.value, 'Unable to reach the server.');
    expect(failed.isLoading.value, isFalse);
  });

  test('mark one and mark all update unread state', () async {
    final repository = _FakeNotificationRepository(
      pages: {
        1: NotificationPage(
          items: [_notification('one'), _notification('two')],
          currentPage: 1,
          lastPage: 1,
          perPage: 20,
          total: 2,
        ),
      },
      unread: 2,
    );
    final controller = NotificationController(repository);
    await controller.loadNotifications();

    await controller.markAsRead(controller.notifications.first);
    expect(controller.notifications.first.isRead, isTrue);
    expect(controller.unreadCount.value, 1);

    await controller.markAllAsRead();
    expect(controller.notifications.every((item) => item.isRead), isTrue);
    expect(controller.unreadCount.value, 0);
  });

  test(
    'deduplicates overlapping pages and stops after the last page',
    () async {
      final repository = _FakeNotificationRepository(
        pages: {
          1: NotificationPage(
            items: [_notification('one'), _notification('two')],
            currentPage: 1,
            lastPage: 2,
            perPage: 20,
            total: 3,
          ),
          2: NotificationPage(
            items: [_notification('two'), _notification('three')],
            currentPage: 2,
            lastPage: 2,
            perPage: 20,
            total: 3,
          ),
        },
      );
      final controller = NotificationController(repository);

      await controller.loadNotifications();
      await controller.loadNotifications();
      await controller.loadNotifications();

      expect(controller.notifications.map((item) => item.id), [
        'one',
        'two',
        'three',
      ]);
      expect(repository.requestedPages, [1, 2]);
      expect(controller.hasMore, isFalse);
    },
  );

  test(
    'refresh replaces loaded pages with a deduplicated first page',
    () async {
      final repository = _FakeNotificationRepository(
        pages: {
          1: NotificationPage(
            items: [_notification('new'), _notification('new')],
            currentPage: 1,
            lastPage: 1,
            perPage: 20,
            total: 1,
          ),
        },
      );
      final controller = NotificationController(repository);
      controller.notifications.add(_notification('stale'));

      await controller.refresh();

      expect(controller.notifications.map((item) => item.id), ['new']);
      expect(controller.currentPage, 1);
    },
  );

  test('load-more failure preserves page one and allows retry', () async {
    final repository = _FakeNotificationRepository(
      pages: {
        1: NotificationPage(
          items: [_notification('one')],
          currentPage: 1,
          lastPage: 2,
          perPage: 20,
          total: 2,
        ),
      },
      errorsByPage: {
        2: const AppError(AppErrorType.network, 'Unable to reach the server.'),
      },
    );
    final controller = NotificationController(repository);

    await controller.loadNotifications();
    await controller.loadNotifications();

    expect(controller.notifications.single.id, 'one');
    expect(controller.errorMessage.value, isNull);
    expect(controller.paginationError.value, 'Unable to reach the server.');
    expect(controller.hasMore, isTrue);
  });

  test('duplicate load-more calls share the in-flight request guard', () async {
    final pageTwo = Completer<NotificationPage>();
    final repository = _FakeNotificationRepository(
      pages: {
        1: NotificationPage(
          items: [_notification('one')],
          currentPage: 1,
          lastPage: 2,
          perPage: 20,
          total: 2,
        ),
      },
      pendingPages: {2: pageTwo},
    );
    final controller = NotificationController(repository);
    await controller.loadNotifications();

    final first = controller.loadNotifications();
    await controller.loadNotifications();
    expect(repository.requestedPages, [1, 2]);
    pageTwo.complete(
      NotificationPage(
        items: [_notification('two')],
        currentPage: 2,
        lastPage: 2,
        perPage: 20,
        total: 2,
      ),
    );
    await first;
  });
}

AppNotification _notification(String id, {bool isRead = false}) =>
    AppNotification(
      id: id,
      type: 'system',
      title: 'Title $id',
      body: 'Body $id',
      data: const {'route': '/notifications'},
      isRead: isRead,
      createdAt: DateTime(2026),
    );

class _FakeNotificationRepository implements NotificationRepository {
  _FakeNotificationRepository({
    this.pages = const {},
    this.unread = 0,
    this.error,
    this.errorsByPage = const {},
    this.pendingPages = const {},
  });
  final Map<int, NotificationPage> pages;
  final int unread;
  final Object? error;
  final Map<int, Object> errorsByPage;
  final Map<int, Completer<NotificationPage>> pendingPages;
  final List<int> requestedPages = [];

  @override
  Future<NotificationPage> getNotifications({
    int page = 1,
    int perPage = 20,
  }) async {
    requestedPages.add(page);
    if (error != null) throw error!;
    if (errorsByPage[page] case final pageError?) throw pageError;
    if (pendingPages[page] case final pending?) return pending.future;
    return pages[page] ??
        const NotificationPage(
          items: [],
          currentPage: 1,
          lastPage: 1,
          perPage: 20,
          total: 0,
        );
  }

  @override
  Future<int> getUnreadCount() async => unread;
  @override
  Future<AppNotification> markAsRead(String id) async =>
      _notification(id, isRead: true);
  @override
  Future<void> markAllAsRead() async {}
  @override
  Future<void> registerDeviceToken({
    required String token,
    required String platform,
    String? deviceName,
  }) async {}
  @override
  Future<void> removeDeviceToken(String token) async {}
}
