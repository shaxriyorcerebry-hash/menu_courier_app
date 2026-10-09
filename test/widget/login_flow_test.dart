import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:menu_courier_app/app/app.dart';
import 'package:menu_courier_app/core/di/injection.dart';
import 'package:menu_courier_app/features/auth/presentation/cubit/auth_cubit.dart';

import '../helpers/fakes.dart';

Future<void> _login(WidgetTester tester, String user, String password) async {
  await tester.enterText(find.widgetWithText(TextFormField, 'Login'), user);
  await tester.enterText(find.widgetWithText(TextFormField, 'Parol'), password);
  await tester.tap(find.text('Kirish'));
  await tester.pumpAndSettle();
}

void main() {
  setUp(
    () => configureDependencies(
      networkDelay: Duration.zero,
      mapTiles: false,
      qrScanner: FakeQrScannerFactory(),
      launcher: FakeExternalAppLauncher(),
    ),
  );
  tearDown(getIt.reset);

  testWidgets('login: validatsiya → rol bloki → kuryer kiradi → chiqish', (
    tester,
  ) async {
    await tester.pumpWidget(const CourierApp());
    await tester.pumpAndSettle();

    // Sessiyasiz /orders → /login
    expect(
      find.text('Admin bergan login va parol bilan kiring'),
      findsOneWidget,
    );

    // 1. Bo'sh forma yuborilmaydi
    await tester.tap(find.text('Kirish'));
    await tester.pumpAndSettle();
    expect(find.text('Login kiritilmadi'), findsOneWidget);
    expect(find.text('Parol kiritilmadi'), findsOneWidget);

    // 2. Oshxona akkaunti — kuryer ilovasiga kirolmaydi
    await _login(tester, 'kitchen', 'kitchen123');
    expect(find.byKey(const Key('login-error')), findsOneWidget);
    expect(find.text('Bu ilova faqat kuryerlar uchun.'), findsOneWidget);
    expect(find.text('Buyurtmalar'), findsNothing);

    // 3. Noto'g'ri parol
    await _login(tester, 'courier', 'xato');
    expect(find.text('Login yoki parol noto\'g\'ri.'), findsOneWidget);

    // 4. Kuryer — buyurtmalar ro'yxati
    await _login(tester, 'courier', 'courier123');
    expect(find.text('Buyurtmalar'), findsOneWidget);
    expect(find.text('Tayyor (${seedCount('ready')})'), findsOneWidget);
    expect(find.text('Yo\'lda (${seedCount('on_the_way')})'), findsOneWidget);
    expect(find.text('4821937'), findsOneWidget);
    expect(find.text('💵 Naqd · 77 000 so\'m'), findsOneWidget);
    expect(find.text('📦 To\'langan'), findsWidgets);

    // 5. Chiqish: "Yo'q" — qoladi, "Ha" — /login
    await tester.tap(find.byTooltip('Menyu'));
    await tester.pumpAndSettle();
    expect(find.text('Akmal Karimov'), findsOneWidget);
    await tester.tap(find.text('Chiqish'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Yo\'q'));
    await tester.pumpAndSettle();
    expect(find.text('Buyurtmalar'), findsOneWidget);

    await tester.tap(find.byTooltip('Menyu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Chiqish'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ha, chiqish'));
    await tester.pumpAndSettle();
    expect(
      find.text('Admin bergan login va parol bilan kiring'),
      findsOneWidget,
    );
    expect(getIt<AuthCubit>().state.isAuthenticated, isFalse);
  });
}
