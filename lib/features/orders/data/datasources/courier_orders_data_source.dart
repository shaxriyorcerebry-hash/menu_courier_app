import 'package:menu_courier_app/features/orders/data/models/order_model.dart';
import 'package:menu_courier_app/features/orders/domain/entities/order_enums.dart';

/// Kuryer endpointlari (kontrakt §4 "Kuryer"). Xato — `ServerException`.
abstract interface class CourierOrdersDataSource {
  /// `GET /courier/orders?status=ready,on_the_way`
  Future<List<OrderModel>> getOrders(Set<OrderStatus> statuses);

  /// Kontraktda alohida endpoint yo'q — remote'da ro'yxatdan topiladi.
  Future<OrderModel> getOrder(int id);

  /// `POST /courier/orders/pickup` `{"order_ids": [...]}`
  Future<List<OrderModel>> pickup(List<int> ids);

  /// `POST /courier/scan` `{qr_token}`
  Future<OrderModel> scan(String qrToken);

  /// `POST /courier/orders/{id}/deliver`
  Future<OrderModel> deliver(int id);
}
