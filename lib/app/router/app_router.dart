import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:menu_courier_app/app/router/app_routes.dart';
import 'package:menu_courier_app/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:menu_courier_app/features/auth/presentation/pages/login_page.dart';
import 'package:menu_courier_app/features/orders/presentation/pages/order_detail_page.dart';
import 'package:menu_courier_app/features/orders/presentation/pages/orders_page.dart';
import 'package:menu_courier_app/features/orders/presentation/pages/scan_page.dart';

/// Sessiyasiz hamma yo'l → /login; kirgandan keyin /login → /orders.
GoRouter buildRouter(AuthCubit auth, {required Listenable refresh}) => GoRouter(
  initialLocation: AppRoutes.orders,
  refreshListenable: refresh,
  redirect: (context, state) {
    final loggedIn = auth.state.isAuthenticated;
    final atLogin = state.matchedLocation == AppRoutes.login;
    if (!loggedIn) return atLogin ? null : AppRoutes.login;
    if (atLogin) return AppRoutes.orders;
    return null;
  },
  routes: [
    GoRoute(
      path: AppRoutes.login,
      builder: (context, state) => const LoginPage(),
    ),
    GoRoute(
      path: AppRoutes.orders,
      builder: (context, state) => const OrdersPage(),
      routes: [
        GoRoute(
          path: ':id',
          builder: (context, state) => OrderDetailPage(
            orderId: int.tryParse(state.pathParameters['id'] ?? '') ?? -1,
          ),
        ),
      ],
    ),
    GoRoute(
      path: AppRoutes.scan,
      builder: (context, state) => const ScanPage(),
    ),
  ],
);

/// Router faqat kirish/chiqishda qayta tekshiriladi — har submit'da emas.
class AuthRefreshListenable extends ChangeNotifier {
  AuthRefreshListenable(AuthCubit auth)
    : _loggedIn = auth.state.isAuthenticated {
    _subscription = auth.stream.listen((state) {
      if (state.isAuthenticated == _loggedIn) return;
      _loggedIn = state.isAuthenticated;
      notifyListeners();
    });
  }

  late final StreamSubscription<AuthState> _subscription;
  bool _loggedIn;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
