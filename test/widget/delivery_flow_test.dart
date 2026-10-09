import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:menu_courier_app/app/app.dart';
import 'package:menu_courier_app/core/di/injection.dart';
import 'package:menu_courier_app/core/services/external_app_launcher.dart';
import 'package:menu_courier_app/features/orders/presentation/widgets/order_map.dart';

import '../helpers/fakes.dart';

late FakeQrScannerFactory scanner;
late FakeExternalAppLauncher launcher;

Future<void> _openAsCourier(WidgetTester tester) async {
  await tester.pumpWidget(const CourierApp());
  await tester.pumpAndSettle();
  await tester.enterText(
    find.widgetWithText(TextFormField, 'Login'),
    'courier',
  );
  await tester.enterText(
    find.widgetWithText(TextFormField, 'Parol'),
    'courier123',
  );
  await tester.tap(find.text('Kirish'));
  await tester.pumpAndSettle();
}

void main() {
  final ready = seedCount('ready');
  final onTheWay = seedCount('on_the_way');

  setUp(() {
    scanner = FakeQrScannerFactory();
    launcher = FakeExternalAppLauncher();
    configureDependencies(
      networkDelay: Duration.zero,
      mapTiles: false,
      qrScanner: scanner,
      launcher: launcher,
    );
  });
  tearDown(getIt.reset);

  testWidgets('bulk "Olib ketdim" → QR skan → "Topshirildi"', (tester) async {
    await _openAsCourier(tester);

    // 1. Ikkita tayyor buyurtmani belgilash
    await tester.tap(find.byKey(const Key('select-101')));
    await tester.tap(find.byKey(const Key('select-102')));
    await tester.pumpAndSettle();
    expect(find.text('2 ta tanlandi'), findsOneWidget);

    await tester.tap(find.text('Olib ketdim (2)'));
    await tester.pumpAndSettle();
    expect(find.text('2 ta buyurtma yo\'lga chiqdi'), findsOneWidget);
    expect(find.text('Tayyor (${ready - 2})'), findsOneWidget);
    expect(find.text('Yo\'lda (${onTheWay + 2})'), findsOneWidget);

    // 2. Mijoz QR kodi (101 — naqd, 77 000)
    scanner.token = seedToken(101);
    await tester.tap(find.text('QR skanerlash'));
    await tester.pumpAndSettle();
    expect(find.text('QR token (debug)'), findsOneWidget);
    await tester.tap(find.byKey(FakeQrScannerFactory.buttonKey));
    await tester.pumpAndSettle();

    expect(find.text('Buyurtma topildi'), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const Key('scan-order-number'))).data,
      '4821937',
    );
    expect(find.text('77 000 so\'m naqd oling'), findsOneWidget);

    // 3. Tasdiq: "Yo'q" — natija ekranida qoladi
    await tester.tap(find.text('Topshirildi'));
    await tester.pumpAndSettle();
    expect(find.text('Yetkazildi va to\'lov olindi?'), findsOneWidget);
    await tester.tap(find.text('Yo\'q'));
    await tester.pumpAndSettle();
    expect(find.text('Buyurtma topildi'), findsOneWidget);

    // 4. "Ha, topshirildi" — ro'yxatga qaytadi, yo'ldagilar kamayadi
    await tester.tap(find.text('Topshirildi'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ha, topshirildi'));
    await tester.pumpAndSettle();
    expect(find.text('№4821937 topshirildi'), findsOneWidget);
    expect(find.text('Buyurtmalar'), findsOneWidget);
    expect(find.text('Yo\'lda (${onTheWay + 1})'), findsOneWidget);
  });

  testWidgets('noto\'g\'ri va "Tayyor" holatdagi QR — xato banneri', (
    tester,
  ) async {
    await _openAsCourier(tester);
    await tester.tap(find.text('QR skanerlash'));
    await tester.pumpAndSettle();

    scanner.token = 'ffffffffffffffffffffffffffffffff';
    await tester.tap(find.byKey(FakeQrScannerFactory.buttonKey));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('scan-error')), findsOneWidget);
    expect(
      find.text('QR kod noto\'g\'ri yoki bu tizimga tegishli emas.'),
      findsOneWidget,
    );

    // Debug maydon orqali: hali olib ketilmagan buyurtma
    await tester.enterText(
      find.widgetWithText(TextField, 'QR token (debug)'),
      seedToken(103),
    );
    await tester.tap(find.byTooltip('Tokenni yuborish'));
    await tester.pumpAndSettle();
    expect(find.textContaining('hali olib ketilmagan'), findsOneWidget);
    expect(find.text('Buyurtma topildi'), findsNothing);
  });

  testWidgets('tafsilot: xarita, "Yo\'nalish" va bitta "Olib ketdim"', (
    tester,
  ) async {
    await _openAsCourier(tester);

    await tester.tap(find.text('3075164'));
    await tester.pumpAndSettle();
    expect(find.text('№ 3075164'), findsOneWidget);
    expect(find.byType(OrderMap), findsOneWidget);
    expect(find.text('Mijoz chekini tekshiring'), findsOneWidget);

    // Navigator tanlash
    await tester.tap(find.text('Yo\'nalish'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Yandex Xaritalar'));
    await tester.pumpAndSettle();
    expect(launcher.opened, [NavigatorApp.yandex]);

    // Olib ketdim → holat "Yo'lda", asosiy tugma — QR skanerlash
    await tester.tap(find.text('Olib ketdim'));
    await tester.pumpAndSettle();
    expect(find.text('Buyurtma yo\'lga chiqdi'), findsOneWidget);
    expect(find.text('Yo\'lda'), findsOneWidget);
    expect(find.text('QR skanerlash'), findsOneWidget);

    // Orqaga — ro'yxat yangilangan
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Tayyor (${ready - 1})'), findsOneWidget);
    expect(find.text('Yo\'lda (${onTheWay + 1})'), findsOneWidget);
  });
}
