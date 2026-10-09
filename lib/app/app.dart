import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:menu_courier_app/app/router/app_router.dart';
import 'package:menu_courier_app/app/theme/app_theme.dart';
import 'package:menu_courier_app/core/di/injection.dart';
import 'package:menu_courier_app/features/auth/presentation/cubit/auth_cubit.dart';

class CourierApp extends StatefulWidget {
  const CourierApp({super.key});

  @override
  State<CourierApp> createState() => _CourierAppState();
}

class _CourierAppState extends State<CourierApp> {
  late final AuthCubit _authCubit;
  late final AuthRefreshListenable _authRefresh;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    // Router va global cubit bir marta yaratiladi — build() da emas
    _authCubit = getIt<AuthCubit>();
    _authRefresh = AuthRefreshListenable(_authCubit);
    _router = buildRouter(_authCubit, refresh: _authRefresh);
  }

  @override
  void dispose() {
    _router.dispose();
    _authRefresh.dispose();
    // _authCubit — get_it egasi, bu yerda close qilinmaydi
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BlocProvider<AuthCubit>.value(
    value: _authCubit,
    child: MaterialApp.router(
      title: 'Kuryer',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      routerConfig: _router,
    ),
  );
}
