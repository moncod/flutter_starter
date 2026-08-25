import 'package:flutter/foundation.dart';

import '../../features/notifications/domain/repositories/notification_repository.dart';
import 'notification_service.dart';

abstract interface class DeviceTokenManager {
  Future<void> registerCurrentToken();
  Future<void> registerToken(String token);
  Future<void> unregisterCurrentToken();
}

class DeviceTokenManagerImpl implements DeviceTokenManager {
  DeviceTokenManagerImpl(this._service, this._repository);

  final NotificationService _service;
  final NotificationRepository _repository;

  @override
  Future<void> registerCurrentToken() async {
    final token = await _service.getToken();
    if (token == null || token.isEmpty) return;
    await registerToken(token);
  }

  @override
  Future<void> registerToken(String token) => _repository.registerDeviceToken(
    token: token,
    platform: _service.platform,
  );

  @override
  Future<void> unregisterCurrentToken() async {
    final token = await _service.getToken();
    if (token == null || token.isEmpty) return;
    try {
      await _repository.removeDeviceToken(token);
    } catch (error) {
      debugPrint('Device token cleanup failed: $error');
    }
  }
}
