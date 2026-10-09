import 'package:flutter_test/flutter_test.dart';
import 'package:menu_courier_app/core/error/failures.dart';
import 'package:menu_courier_app/features/orders/data/datasources/courier_orders_mock_data_source.dart';
import 'package:menu_courier_app/features/orders/data/repositories/courier_orders_repository_impl.dart';
import 'package:menu_courier_app/features/orders/domain/entities/order_enums.dart';
import 'package:menu_courier_app/features/orders/presentation/cubit/scan_cubit.dart';
import 'package:menu_courier_app/features/orders/presentation/widgets/order_labels.dart';

import '../../../helpers/fakes.dart';

void main() {
  late CourierOrdersMockDataSource source;
  late CourierOrdersRepositoryImpl repository;
  late ScanCubit cubit;

  setUp(() {
    source = CourierOrdersMockDataSource(delay: Duration.zero);
    repository = CourierOrdersRepositoryImpl(source);
    cubit = ScanCubit(repository);
  });
  tearDown(() => cubit.close());

  test('to\'g\'ri token (yo\'lda, naqd) — buyurtma va ko\'rsatma', () async {
    await cubit.submit('  ${seedToken(108)}\n');
    expect(cubit.state.status, ScanStatus.found);
    expect(cubit.state.order?.number, '8450926');
    expect(cubit.state.order?.paymentInstruction, '42 000 so\'m naqd oling');
  });

  test('to\'lov turiga qarab ko\'rsatma', () async {
    await cubit.submit(seedToken(109));
    expect(cubit.state.order?.paymentInstruction, 'Mijoz chekini tekshiring');
    cubit.rescan();
    await cubit.submit(seedToken(110));
    expect(
      cubit.state.order?.paymentInstruction,
      'Pul olinmaydi (oldindan to\'langan)',
    );
  });

  test('noma\'lum token — InvalidQrFailure, skaner davom etadi', () async {
    await cubit.submit('deadbeef');
    expect(cubit.state.status, ScanStatus.scanning);
    expect(cubit.state.errorMessage, const InvalidQrFailure().message);
    expect(
      (await repository.scan('deadbeef')).getLeft().toNullable(),
      isA<InvalidQrFailure>(),
    );
  });

  test('noto\'g\'ri holat — "Tayyor" va "Topshirildi" rad etiladi', () async {
    await cubit.submit(seedToken(101));
    expect(cubit.state.status, ScanStatus.scanning);
    expect(cubit.state.errorMessage, contains('olib ketilmagan'));

    await cubit.submit(seedToken(113));
    expect(cubit.state.errorMessage, contains('allaqachon topshirilgan'));
    expect(
      (await repository.scan(seedToken(114))).getLeft().toNullable(),
      isA<ConflictFailure>(),
    );
  });

  test('tekshirilayotganda takroriy skan e\'tiborsiz', () async {
    final first = cubit.submit(seedToken(108));
    await cubit.submit(seedToken(109));
    await first;
    expect(cubit.state.order?.id, 108);
  });

  test('deliver — delivered, ro\'yxatdan chiqadi', () async {
    await cubit.submit(seedToken(111));
    await cubit.deliver();
    expect(cubit.state.status, ScanStatus.delivered);
    expect(cubit.state.order?.status, OrderStatus.delivered);
    final active = await source.getOrders({
      OrderStatus.ready,
      OrderStatus.onTheWay,
    });
    expect(active.map((o) => o.id), isNot(contains(111)));
  });

  test(
    'deliver 409 — boshqa joyda topshirilgan, natija ekranida qoladi',
    () async {
      await cubit.submit(seedToken(112));
      await source.deliver(112);
      await cubit.deliver();
      expect(cubit.state.status, ScanStatus.found);
      expect(cubit.state.errorMessage, contains('topshirib bo\'lmaydi'));
    },
  );
}
