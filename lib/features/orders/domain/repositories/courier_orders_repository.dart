import 'package:menu_courier_app/core/utils/typedefs.dart';
import 'package:menu_courier_app/features/orders/domain/entities/courier_order.dart';

abstract interface class CourierOrdersRepository {
  /// `ready` va `on_the_way` buyurtmalar.
  ResultFuture<List<CourierOrder>> getActiveOrders();

  ResultFuture<CourierOrder> getOrder(int id);

  /// Bulk `ready → on_the_way`. Bittasi mos kelmasa — `ConflictFailure`.
  ResultFuture<List<CourierOrder>> pickup(List<int> ids);

  /// Noma'lum token — `InvalidQrFailure`, `on_the_way` emas — `ConflictFailure`.
  ResultFuture<CourierOrder> scan(String qrToken);

  /// `on_the_way → delivered` (yetkazildi va to'lov olindi, BR-15).
  ResultFuture<CourierOrder> deliver(int id);
}
