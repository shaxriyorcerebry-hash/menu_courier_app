import 'package:flutter_test/flutter_test.dart';
import 'package:menu_courier_app/features/orders/data/datasources/courier_orders_mock_data_source.dart';
import 'package:menu_courier_app/features/orders/data/repositories/courier_orders_repository_impl.dart';
import 'package:menu_courier_app/features/orders/domain/entities/order_enums.dart';
import 'package:menu_courier_app/features/orders/presentation/cubit/orders_cubit.dart';

import '../../../helpers/fakes.dart';

void main() {
  late CourierOrdersMockDataSource source;
  late OrdersCubit cubit;

  setUp(() async {
    source = CourierOrdersMockDataSource(delay: Duration.zero);
    cubit = OrdersCubit(CourierOrdersRepositoryImpl(source));
    await cubit.load();
  });
  tearDown(() => cubit.close());

  test('load — faqat ready va on_the_way, tablarga ajraladi', () {
    expect(cubit.state.status, OrdersStatus.success);
    expect(cubit.state.ready.length, seedCount('ready'));
    expect(cubit.state.onTheWay.length, seedCount('on_the_way'));
    expect(cubit.state.orders.map((o) => o.status).toSet(), {
      OrderStatus.ready,
      OrderStatus.onTheWay,
    });
  });

  test('tanlash faqat "Tayyor" buyurtmalarda ishlaydi', () {
    cubit
      ..toggleSelection(101)
      ..toggleSelection(102)
      ..toggleSelection(108); // yo'lda — e'tiborsiz
    expect(cubit.state.selectedIds, {101, 102});
    cubit.toggleSelection(101);
    expect(cubit.state.selectedIds, {102});
    cubit.selectAllReady();
    expect(cubit.state.selectedIds.length, seedCount('ready'));
    cubit.clearSelection();
    expect(cubit.state.selectedIds, isEmpty);
  });

  test('bulk pickup — tanlanganlar "Yo\'lda" ga o\'tadi', () async {
    cubit
      ..toggleSelection(101)
      ..toggleSelection(103)
      ..toggleSelection(105);
    await cubit.pickupSelected();

    final state = cubit.state;
    expect(state.isPickingUp, isFalse);
    expect(state.selectedIds, isEmpty);
    expect(state.pickupTick, 1);
    expect(state.pickedUpCount, 3);
    expect(state.ready.length, seedCount('ready') - 3);
    expect(state.onTheWay.map((o) => o.id), containsAll([101, 103, 105]));
    // "Server" ham yangilangan
    final fresh = await source.getOrders({OrderStatus.onTheWay});
    expect(fresh.map((o) => o.id), containsAll([101, 103, 105]));
  });

  test(
    '409 — eskirgan tanlov: hech biri o\'tmaydi, ro\'yxat yangilanadi',
    () async {
      cubit
        ..toggleSelection(101)
        ..toggleSelection(102);
      // Boshqa qurilmadan 102 allaqachon olingan
      await source.pickup([102]);

      await cubit.pickupSelected();

      final state = cubit.state;
      expect(state.errorMessage, contains('3075164'));
      expect(state.selectedIds, isEmpty);
      expect(state.pickupTick, 0);
      // BR-14 atomar: 101 o'zgarmagan, 102 yangi ro'yxatda "Yo'lda"
      expect(state.ready.map((o) => o.id), contains(101));
      expect(state.onTheWay.map((o) => o.id), contains(102));
    },
  );

  test('silent load — o\'zgargan holatda tanlov tozalanadi', () async {
    cubit.toggleSelection(104);
    await source.pickup([104]);
    await cubit.load(silent: true);
    expect(cubit.state.selectedIds, isEmpty);
    expect(cubit.state.status, OrdersStatus.success);
  });
}
