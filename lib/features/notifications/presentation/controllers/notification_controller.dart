import 'package:flutter/foundation.dart';
import 'package:mobx/mobx.dart';

import '../../../../core/errors/app_error.dart';
import '../../domain/entities/app_notification.dart';
import '../../domain/repositories/notification_repository.dart';

class NotificationController extends ChangeNotifier {
  NotificationController(this._repository);

  final NotificationRepository _repository;
  final ObservableList<AppNotification> notifications = ObservableList();
  final Observable<int> unreadCount = Observable(0);
  final Observable<bool> isLoading = Observable(false);
  final Observable<bool> isLoadingMore = Observable(false);
  final Observable<String?> errorMessage = Observable(null);
  final Observable<String?> paginationError = Observable(null);
  int _currentPage = 0;
  int _lastPage = 1;

  bool get hasMore => _currentPage < _lastPage;
  int get currentPage => _currentPage;
  int get lastPage => _lastPage;

  Future<void> loadNotifications({bool refresh = false}) async {
    if (isLoading.value || isLoadingMore.value) return;
    final nextPage = refresh || _currentPage == 0 ? 1 : _currentPage + 1;
    if (!refresh && _currentPage > 0 && !hasMore) return;
    runInAction(() {
      if (nextPage == 1) {
        isLoading.value = true;
      } else {
        isLoadingMore.value = true;
      }
      if (nextPage == 1) {
        errorMessage.value = null;
        paginationError.value = null;
      } else {
        paginationError.value = null;
      }
    });
    try {
      final page = await _repository.getNotifications(page: nextPage);
      runInAction(() {
        if (nextPage == 1) {
          notifications
            ..clear()
            ..addAll(_uniqueById(page.items));
        } else {
          final existingIds = notifications.map((item) => item.id).toSet();
          notifications.addAll(
            page.items.where((item) => existingIds.add(item.id)),
          );
        }
        _currentPage = page.currentPage;
        _lastPage = page.lastPage;
        paginationError.value = null;
      });
      await loadUnreadCount();
    } catch (error) {
      runInAction(() {
        if (nextPage == 1) {
          errorMessage.value = _message(error);
        } else {
          paginationError.value = _message(error);
        }
      });
    } finally {
      runInAction(() {
        isLoading.value = false;
        isLoadingMore.value = false;
      });
      notifyListeners();
    }
  }

  Future<void> refresh() => loadNotifications(refresh: true);

  Future<void> loadUnreadCount() async {
    try {
      final count = await _repository.getUnreadCount();
      runInAction(() => unreadCount.value = count);
      notifyListeners();
    } catch (_) {
      // Badge refresh failure must not disrupt the rest of the application.
    }
  }

  Future<void> markAsRead(AppNotification notification) async {
    if (notification.isRead) return;
    try {
      final updated = await _repository.markAsRead(notification.id);
      final index = notifications.indexWhere(
        (item) => item.id == notification.id,
      );
      runInAction(() {
        if (index >= 0) notifications[index] = updated;
        if (unreadCount.value > 0) unreadCount.value--;
      });
      notifyListeners();
    } catch (error) {
      runInAction(() => errorMessage.value = _message(error));
    }
  }

  Future<void> markAsReadById(String id) async {
    final existing = notifications.where((item) => item.id == id).firstOrNull;
    if (existing != null) {
      await markAsRead(existing);
      return;
    }
    try {
      await _repository.markAsRead(id);
      await loadUnreadCount();
    } catch (_) {
      // A stale or foreign push ID must not prevent safe navigation.
    }
  }

  Future<void> markAllAsRead() async {
    if (unreadCount.value == 0) return;
    try {
      await _repository.markAllAsRead();
      final now = DateTime.now();
      runInAction(() {
        for (var index = 0; index < notifications.length; index++) {
          notifications[index] = notifications[index].copyWith(
            isRead: true,
            readAt: now,
          );
        }
        unreadCount.value = 0;
      });
      notifyListeners();
    } catch (error) {
      runInAction(() => errorMessage.value = _message(error));
    }
  }

  Future<void> onPushReceived() async {
    await Future.wait([refresh(), loadUnreadCount()]);
  }

  List<AppNotification> _uniqueById(Iterable<AppNotification> items) {
    final ids = <String>{};
    return items.where((item) => ids.add(item.id)).toList(growable: false);
  }

  String _message(Object error) => error is AppError
      ? error.message
      : 'Unable to load notifications. Please try again.';
}
