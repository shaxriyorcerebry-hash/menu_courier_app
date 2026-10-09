import 'package:flutter_test/flutter_test.dart';
import 'package:menu_courier_app/core/utils/money.dart';

void main() {
  test('summa minglar bo\'yicha ajratiladi', () {
    expect(formatSum(0), '0 so\'m');
    expect(formatSum(7000), '7 000 so\'m');
    expect(formatSum(45000), '45 000 so\'m');
    expect(formatSum(1530000), '1 530 000 so\'m');
  });
}
