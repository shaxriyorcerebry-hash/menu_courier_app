import 'package:menu_courier_app/core/error/failures.dart';
import 'package:menu_courier_app/core/utils/guard.dart';
import 'package:menu_courier_app/core/utils/typedefs.dart';
import 'package:menu_courier_app/features/orders/data/datasources/courier_orders_data_source.dart';
import 'package:menu_courier_app/features/orders/domain/entities/courier_order.dart';
import 'package:menu_courier_app/features/orders/domain/entities/order_enums.dart';
import 'package:menu_courier_app/features/orders/domain/repositories/courier_orders_repository.dart';

class CourierOrdersRepositoryImpl implements CourierOrdersRepository {
  const CourierOrdersRepositoryImpl(this._source);

  final CourierOrdersDataSource _source;

  @override
  ResultFuture<List<CourierOrder>> getActiveOrders() => guard(() async {
    final models = await _source.getOrders(const {
      OrderStatus.ready,
      OrderStatus.onTheWay,
    });
    return [for (final m in models) m.toEntity()];
  });

  @override
  ResultFuture<CourierOrder> getOrder(int id) =>
      guard(() async => (await _source.getOrder(id)).toEntity());

  @override
  ResultFuture<List<CourierOrder>> pickup(List<int> ids) => guard(() async {
    final models = await _source.pickup(ids);
    return [for (final m in models) m.toEntity()];
  });

  @override
  ResultFuture<CourierOrder> scan(String qrToken) async {
    final result = await guard(
      () async => (await _source.scan(qrToken)).toEntity(),
    );
    // Skanerda 404 = "bunday QR yo'q", oddiy "topilmadi" emas
    return result.mapLeft(
      (f) => f is NotFoundFailure ? const InvalidQrFailure() : f,
    );
  }

  @override
  ResultFuture<CourierOrder> deliver(int id) =>
      guard(() async => (await _source.deliver(id)).toEntity());
}
