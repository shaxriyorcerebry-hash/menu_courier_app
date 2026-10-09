import 'package:menu_courier_app/features/orders/domain/entities/courier_order.dart';
import 'package:menu_courier_app/features/orders/domain/entities/geo_point.dart';
import 'package:menu_courier_app/features/orders/domain/entities/order_enums.dart';
import 'package:menu_courier_app/features/orders/domain/entities/order_item.dart';

/// Kontrakt JSON kalitlari (snake_case) ↔ domain.
class OrderModel {
  const OrderModel({
    required this.id,
    required this.number,
    required this.status,
    required this.type,
    required this.paymentType,
    required this.lat,
    required this.lng,
    required this.addressNote,
    required this.total,
    required this.items,
    this.qrToken,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) => OrderModel(
    id: json['id'] as int,
    // Server raqamni int qilib yuborsa ham boshidagi nollar yo'qolmasin
    number: '${json['number']}'.padLeft(7, '0'),
    status: _decode(OrderStatus.values, _statusCodes, json['status']),
    type: _decode(OrderType.values, _typeCodes, json['order_type']),
    paymentType: _decode(
      PaymentType.values,
      _paymentCodes,
      json['payment_type'],
    ),
    lat: (json['lat'] as num).toDouble(),
    lng: (json['lng'] as num).toDouble(),
    addressNote: json['address_note'] as String? ?? '',
    total: (json['total'] as num).toInt(),
    items: [
      for (final item in json['items'] as List<dynamic>? ?? const [])
        OrderItemModel.fromJson(item as Map<String, dynamic>),
    ],
    qrToken: json['qr_token'] as String?,
  );

  final int id;
  final String number;
  final OrderStatus status;
  final OrderType type;
  final PaymentType paymentType;
  final double lat;
  final double lng;
  final String addressNote;
  final int total;
  final List<OrderItemModel> items;

  /// Faqat mijoz tomonida keladi; kuryer javoblarida bo'lmaydi.
  final String? qrToken;

  Map<String, dynamic> toJson() => {
    'id': id,
    'number': number,
    'status': _statusCodes[status],
    'order_type': _typeCodes[type],
    'payment_type': _paymentCodes[paymentType],
    'lat': lat,
    'lng': lng,
    'address_note': addressNote,
    'total': total,
    'items': [for (final item in items) item.toJson()],
    'qr_token': ?qrToken,
  };

  CourierOrder toEntity() => CourierOrder(
    id: id,
    number: number,
    status: status,
    type: type,
    paymentType: paymentType,
    location: GeoPoint(lat, lng),
    addressNote: addressNote,
    total: total,
    items: [for (final item in items) item.toEntity()],
  );

  static String statusCode(OrderStatus status) => _statusCodes[status]!;

  static const Map<OrderStatus, String> _statusCodes = {
    OrderStatus.accepted: 'accepted',
    OrderStatus.ready: 'ready',
    OrderStatus.onTheWay: 'on_the_way',
    OrderStatus.delivered: 'delivered',
    OrderStatus.cancelled: 'cancelled',
  };

  static const Map<OrderType, String> _typeCodes = {
    OrderType.daily: 'daily',
    OrderType.package: 'package',
  };

  static const Map<PaymentType, String> _paymentCodes = {
    PaymentType.cash: 'cash',
    PaymentType.cardTransfer: 'card_transfer',
    PaymentType.prepaid: 'prepaid',
  };

  /// Noma'lum qiymat jim o'tib ketmasin — kontrakt buzilganini darhol ko'rsatadi.
  static T _decode<T>(List<T> values, Map<T, String> codes, Object? raw) =>
      values.firstWhere(
        (v) => codes[v] == raw,
        orElse: () => throw FormatException('Noma\'lum enum qiymati: $raw'),
      );
}

class OrderItemModel {
  const OrderItemModel({
    required this.setSlot,
    required this.name,
    required this.qty,
  });

  factory OrderItemModel.fromJson(Map<String, dynamic> json) => OrderItemModel(
    setSlot: json['set_slot'] as int,
    name: json['set_name'] as String,
    qty: json['qty'] as int,
  );

  final int setSlot;
  final String name;
  final int qty;

  Map<String, dynamic> toJson() => {
    'set_slot': setSlot,
    'set_name': name,
    'qty': qty,
  };

  OrderItem toEntity() => OrderItem(setSlot: setSlot, name: name, qty: qty);
}
