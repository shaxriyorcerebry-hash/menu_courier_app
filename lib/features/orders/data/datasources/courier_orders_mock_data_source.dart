import 'package:menu_courier_app/core/error/exceptions.dart';
import 'package:menu_courier_app/features/orders/data/datasources/courier_orders_data_source.dart';
import 'package:menu_courier_app/features/orders/data/datasources/mock_orders_seed.dart';
import 'package:menu_courier_app/features/orders/data/models/order_model.dart';
import 'package:menu_courier_app/features/orders/domain/entities/order_enums.dart';

/// Backend hali yo'q — server xotirada simulyatsiya qilinadi, BR-14 holat
/// o'tishlari va 404/409 javoblari bilan. Har instance o'z nusxasiga ega
/// (testlar bir-biriga ta'sir qilmaydi).
///
/// Backend tayyor bo'lganda `CourierOrdersRemoteDataSource` bilan almashadi.
class CourierOrdersMockDataSource implements CourierOrdersDataSource {
  CourierOrdersMockDataSource({
    this.delay = const Duration(milliseconds: 600),
    List<Map<String, dynamic>> seed = mockOrderRows,
  }) : _rows = [for (final row in seed) Map<String, dynamic>.of(row)];

  final Duration delay;
  final List<Map<String, dynamic>> _rows;

  static const String _ready = 'ready';
  static const String _onTheWay = 'on_the_way';
  static const String _delivered = 'delivered';

  @override
  Future<List<OrderModel>> getOrders(Set<OrderStatus> statuses) async {
    await Future<void>.delayed(delay);
    final codes = statuses.map(OrderModel.statusCode).toSet();
    return [
      for (final row in _rows)
        if (codes.contains(row['status'])) _response(row),
    ];
  }

  @override
  Future<OrderModel> getOrder(int id) async {
    await Future<void>.delayed(delay);
    return _response(_byId(id));
  }

  @override
  Future<List<OrderModel>> pickup(List<int> ids) async {
    await Future<void>.delayed(delay);
    final rows = [for (final id in ids.toSet()) _byId(id)];
    // Hammasi yoki hech biri: bittasi `ready` bo'lmasa hech narsa o'zgarmaydi
    for (final row in rows) {
      if (row['status'] != _ready) {
        throw ServerException(
          409,
          '№${row['number']} ni olib bo\'lmaydi — holati: '
          '${_statusLabel(row['status'])}.',
        );
      }
    }
    for (final row in rows) {
      row['status'] = _onTheWay;
    }
    return [for (final row in rows) _response(row)];
  }

  @override
  Future<OrderModel> scan(String qrToken) async {
    await Future<void>.delayed(delay);
    final row = _rows.where((r) => r['qr_token'] == qrToken).firstOrNull;
    if (row == null) throw const ServerException(404);
    final number = row['number'];
    // Faqat yo'ldagi buyurtma topshiriladi — qolganlari sababi bilan rad etiladi
    final conflict = switch (row['status']) {
      _onTheWay => null,
      _ready =>
        '№$number hali olib ketilmagan — avval "Olib ketdim" ni bosing.',
      _delivered => '№$number allaqachon topshirilgan.',
      'cancelled' => '№$number bekor qilingan.',
      _ => '№$number hali tayyor emas.',
    };
    if (conflict != null) throw ServerException(409, conflict);
    return _response(row);
  }

  @override
  Future<OrderModel> deliver(int id) async {
    await Future<void>.delayed(delay);
    final row = _byId(id);
    if (row['status'] != _onTheWay) {
      throw ServerException(
        409,
        '№${row['number']} ni topshirib bo\'lmaydi — holati: '
        '${_statusLabel(row['status'])}.',
      );
    }
    row['status'] = _delivered;
    return _response(row);
  }

  Map<String, dynamic> _byId(int id) {
    final row = _rows.where((r) => r['id'] == id).firstOrNull;
    if (row == null) throw const ServerException(404, 'Buyurtma topilmadi.');
    return row;
  }

  /// Kuryerga token qaytarilmaydi — aks holda QR skanersiz topshirish mumkin bo'lardi.
  static OrderModel _response(Map<String, dynamic> row) =>
      OrderModel.fromJson(Map.of(row)..remove('qr_token'));

  static String _statusLabel(Object? code) => switch (code) {
    'accepted' => 'Qabul qilindi',
    _ready => 'Tayyor',
    _onTheWay => 'Yo\'lda',
    _delivered => 'Topshirildi',
    'cancelled' => 'Bekor qilindi',
    _ => '$code',
  };
}
