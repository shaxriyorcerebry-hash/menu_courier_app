import 'package:equatable/equatable.dart';
import 'package:menu_courier_app/features/orders/domain/entities/geo_point.dart';
import 'package:menu_courier_app/features/orders/domain/entities/order_enums.dart';
import 'package:menu_courier_app/features/orders/domain/entities/order_item.dart';

/// Kuryer ko'radigan buyurtma. `qr_token` bu yerda yo'q — kuryer uni faqat
/// mijozning QR kodidan oladi (BR-6).
final class CourierOrder extends Equatable {
  const CourierOrder({
    required this.id,
    required this.number,
    required this.status,
    required this.type,
    required this.paymentType,
    required this.location,
    required this.addressNote,
    required this.total,
    required this.items,
  });

  final int id;

  /// 7 xonali, kun ichida noyob (BR-5).
  final String number;
  final OrderStatus status;
  final OrderType type;
  final PaymentType paymentType;
  final GeoPoint location;
  final String addressNote;

  /// So'mda, buyurtma paytida qotirilgan (BR-9).
  final int total;
  final List<OrderItem> items;

  bool get canPickUp => status == OrderStatus.ready;
  bool get canDeliver => status == OrderStatus.onTheWay;

  @override
  List<Object?> get props => [
    id,
    number,
    status,
    type,
    paymentType,
    location,
    addressNote,
    total,
    items,
  ];
}
