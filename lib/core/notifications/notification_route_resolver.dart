abstract final class NotificationRouteResolver {
  static const Set<String> allowedRoutes = {'/notifications'};

  static String resolve(Object? route) =>
      route is String && allowedRoutes.contains(route)
      ? route
      : '/notifications';
}
