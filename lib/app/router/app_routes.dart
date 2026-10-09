abstract final class AppRoutes {
  static const String login = '/login';
  static const String orders = '/orders';
  static const String scan = '/scan';

  static String order(int id) => '$orders/$id';
}
