import 'package:get_it/get_it.dart';
import 'package:menu_courier_app/core/services/external_app_launcher.dart';
import 'package:menu_courier_app/features/auth/data/datasources/auth_data_source.dart';
import 'package:menu_courier_app/features/auth/data/datasources/auth_mock_data_source.dart';
import 'package:menu_courier_app/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:menu_courier_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:menu_courier_app/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:menu_courier_app/features/orders/data/datasources/courier_orders_data_source.dart';
import 'package:menu_courier_app/features/orders/data/datasources/courier_orders_mock_data_source.dart';
import 'package:menu_courier_app/features/orders/data/repositories/courier_orders_repository_impl.dart';
import 'package:menu_courier_app/features/orders/domain/repositories/courier_orders_repository.dart';
import 'package:menu_courier_app/features/orders/presentation/cubit/order_detail_cubit.dart';
import 'package:menu_courier_app/features/orders/presentation/cubit/orders_cubit.dart';
import 'package:menu_courier_app/features/orders/presentation/cubit/scan_cubit.dart';
import 'package:menu_courier_app/features/orders/presentation/widgets/order_map.dart';
import 'package:menu_courier_app/features/orders/presentation/widgets/qr_scanner.dart';

final GetIt getIt = GetIt.instance;

/// Qo'lda ro'yxatdan o'tkazish (injectable/codegen hozircha yo'q).
///
/// Testlarda: kechikish `Duration.zero`, xarita tile'lari o'chiq (tarmoq yo'q),
/// kamera va tashqi ilovalar soxtasi bilan almashtiriladi.
void configureDependencies({
  Duration networkDelay = const Duration(milliseconds: 600),
  bool mapTiles = true,
  QrScannerFactory qrScanner = const CameraQrScannerFactory(),
  ExternalAppLauncher launcher = const UrlExternalAppLauncher(),
}) {
  getIt
    ..registerSingleton<MapTilesConfig>(MapTilesConfig(enabled: mapTiles))
    ..registerSingleton<QrScannerFactory>(qrScanner)
    ..registerSingleton<ExternalAppLauncher>(launcher)
    // Mock'lar: backend tayyor bo'lganda faqat shu ikki qator almashadi
    ..registerLazySingleton<AuthDataSource>(
      () => AuthMockDataSource(delay: networkDelay),
    )
    ..registerLazySingleton<CourierOrdersDataSource>(
      () => CourierOrdersMockDataSource(delay: networkDelay),
    )
    ..registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl(getIt()))
    ..registerLazySingleton<AuthCubit>(
      () => AuthCubit(getIt()),
      dispose: (cubit) => cubit.close(),
    )
    ..registerLazySingleton<CourierOrdersRepository>(
      () => CourierOrdersRepositoryImpl(getIt()),
    )
    ..registerFactory<OrdersCubit>(() => OrdersCubit(getIt()))
    ..registerFactory<OrderDetailCubit>(() => OrderDetailCubit(getIt()))
    ..registerFactory<ScanCubit>(() => ScanCubit(getIt()));
}
