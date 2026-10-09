import 'package:flutter_test/flutter_test.dart';
import 'package:menu_courier_app/features/orders/data/models/order_model.dart';
import 'package:menu_courier_app/features/orders/domain/entities/geo_point.dart';
import 'package:menu_courier_app/features/orders/domain/entities/order_enums.dart';

Map<String, dynamic> _json({Object number = '0451230'}) => {
  'id': 42,
  'number': number,
  'status': 'on_the_way',
  'order_type': 'package',
  'payment_type': 'card_transfer',
  'lat': 41.31,
  'lng': 69,
  'address_note': '2-podyezd',
  'total': 45000,
  'items': [
    {'set_slot': 1, 'set_name': '1-set', 'qty': 2},
  ],
  'qr_token': 'abc123',
};

void main() {
  test('fromJson — kontrakt kalitlari va enum qiymatlari', () {
    final model = OrderModel.fromJson(_json());
    expect(model.number, '0451230');
    expect(model.status, OrderStatus.onTheWay);
    expect(model.type, OrderType.package);
    expect(model.paymentType, PaymentType.cardTransfer);
    expect(model.lng, 69.0);
    expect(model.qrToken, 'abc123');

    final order = model.toEntity();
    expect(order.location, const GeoPoint(41.31, 69));
    expect(order.items.single.qty, 2);
    expect(order.canDeliver, isTrue);
    expect(order.canPickUp, isFalse);
  });

  test('raqam int bo\'lib kelsa — boshidagi nollar tiklanadi', () {
    expect(OrderModel.fromJson(_json(number: 451230)).number, '0451230');
  });

  test('toJson → fromJson aylanma', () {
    final json = OrderModel.fromJson(_json()).toJson();
    expect(json['status'], 'on_the_way');
    expect(json['payment_type'], 'card_transfer');
    expect(
      OrderModel.fromJson(json).toEntity(),
      OrderModel.fromJson(_json()).toEntity(),
    );
  });

  test('qr_token bo\'lmasa toJson\'ga yozilmaydi', () {
    final json = Map.of(_json())..remove('qr_token');
    expect(OrderModel.fromJson(json).toJson().containsKey('qr_token'), isFalse);
  });

  test('noma\'lum holat — FormatException', () {
    final json = Map.of(_json())..['status'] = 'lost';
    expect(() => OrderModel.fromJson(json), throwsFormatException);
  });
}
