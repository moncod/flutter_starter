import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../shared/widgets/app_empty.dart';
import '../../../../shared/widgets/app_error.dart' as widgets;
import '../../../../shared/widgets/app_loading.dart';
import '../../../../shared/widgets/app_scaffold.dart';
import '../../domain/entities/app_notification.dart';
import '../controllers/notification_controller.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_loadMore);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NotificationController>().loadNotifications(refresh: true);
    });
  }

  void _loadMore() {
    if (_scrollController.position.extentAfter < 240) {
      context.read<NotificationController>().loadNotifications();
    }
  }

  void _goBack() {
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop();
    } else {
      context.go('/dashboard');
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.read<NotificationController>();
    final canPop = Navigator.of(context).canPop();
    return PopScope(
      canPop: canPop,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.go('/dashboard');
      },
      child: AppScaffold(
        appBar: AppBar(
          leading: BackButton(onPressed: _goBack),
          title: const Text('Notifications'),
          actions: [
            Observer(
              builder: (_) => TextButton(
                onPressed: controller.unreadCount.value > 0
                    ? controller.markAllAsRead
                    : null,
                child: const Text('Mark all read'),
              ),
            ),
          ],
        ),
        body: Observer(
          builder: (_) {
            if (controller.isLoading.value &&
                controller.notifications.isEmpty) {
              return const AppLoading(message: 'Loading notifications...');
            }
            if (controller.errorMessage.value != null &&
                controller.notifications.isEmpty) {
              return widgets.AppError(
                message: controller.errorMessage.value!,
                onRetry: () => controller.loadNotifications(refresh: true),
              );
            }
            if (controller.notifications.isEmpty) {
              return RefreshIndicator(
                onRefresh: controller.refresh,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: const [
                    SizedBox(
                      height: 360,
                      child: AppEmpty(message: 'No notifications yet.'),
                    ),
                  ],
                ),
              );
            }
            return RefreshIndicator(
              onRefresh: controller.refresh,
              child: ListView.separated(
                controller: _scrollController,
                itemCount:
                    controller.notifications.length +
                    (controller.isLoadingMore.value ||
                            controller.paginationError.value != null
                        ? 1
                        : 0),
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  if (index == controller.notifications.length) {
                    final error = controller.paginationError.value;
                    return Padding(
                      padding: const EdgeInsets.all(16),
                      child: Center(
                        child: error == null
                            ? const CircularProgressIndicator()
                            : TextButton.icon(
                                onPressed: controller.loadNotifications,
                                icon: const Icon(Icons.refresh),
                                label: const Text('Retry loading more'),
                              ),
                      ),
                    );
                  }
                  final notification = controller.notifications[index];
                  return _NotificationTile(
                    notification: notification,
                    onTap: () => controller.markAsRead(notification),
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({required this.notification, required this.onTap});
  final AppNotification notification;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: notification.isRead
        ? Colors.transparent
        : Theme.of(
            context,
          ).colorScheme.primaryContainer.withValues(alpha: 0.25),
    child: ListTile(
      onTap: onTap,
      leading: Icon(
        notification.isRead ? Icons.circle_outlined : Icons.circle,
        size: 12,
        color: notification.isRead
            ? null
            : Theme.of(context).colorScheme.primary,
      ),
      title: Text(
        notification.title,
        style: notification.isRead
            ? null
            : const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        '${notification.body}\n${_relativeTime(notification.createdAt)}',
      ),
      isThreeLine: true,
    ),
  );
}

String _relativeTime(DateTime value) {
  final difference = DateTime.now().difference(value.toLocal());
  if (difference.inMinutes < 1) {
    return 'Just now';
  }
  if (difference.inMinutes < 60) {
    return '${difference.inMinutes} min ago';
  }
  if (difference.inHours < 24) {
    return '${difference.inHours} hour${difference.inHours == 1 ? '' : 's'} ago';
  }
  if (difference.inDays == 1) {
    return 'Yesterday';
  }
  return '${difference.inDays} days ago';
}
