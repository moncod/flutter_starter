import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_starter/core/notifications/notification_route_resolver.dart';

void main() {
  test('allows known notification destinations', () {
    expect(
      NotificationRouteResolver.resolve('/notifications'),
      '/notifications',
    );
  });

  test('falls back safely for missing or untrusted destinations', () {
    expect(NotificationRouteResolver.resolve('/settings'), '/notifications');
    expect(NotificationRouteResolver.resolve(null), '/notifications');
    expect(NotificationRouteResolver.resolve(42), '/notifications');
  });
}
