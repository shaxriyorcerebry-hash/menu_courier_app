import 'package:flutter/material.dart';
import 'package:menu_courier_app/core/services/external_app_launcher.dart';
import 'package:menu_courier_app/features/orders/data/datasources/mock_orders_seed.dart';
import 'package:menu_courier_app/features/orders/presentation/widgets/qr_scanner.dart';

/// Kamera o'rniga tugma: bosilganda [token] "skanerlanadi".
class FakeQrScannerFactory implements QrScannerFactory {
  String token = '';

  static const Key buttonKey = Key('fake-scan');

  @override
  Widget build(
    BuildContext context, {
    required ValueChanged<String> onScanned,
  }) => Center(
    child: TextButton(
      key: buttonKey,
      onPressed: () => onScanned(token),
      child: const Text('Soxta skaner'),
    ),
  );
}

class FakeExternalAppLauncher implements ExternalAppLauncher {
  final List<NavigatorApp> opened = [];

  @override
  Future<bool> openNavigator(
    NavigatorApp app, {
    required double lat,
    required double lng,
  }) async {
    opened.add(app);
    return true;
  }

  @override
  bool get canOpenAppSettings => false;

  @override
  Future<bool> openAppSettings() async => false;
}

/// Seed'dan qator — testlar raqam/token'ni qo'lda takrorlamasin.
Map<String, dynamic> seedRow(int id) =>
    mockOrderRows.firstWhere((r) => r['id'] == id);

String seedToken(int id) => seedRow(id)['qr_token'] as String;

int seedCount(String status) =>
    mockOrderRows.where((r) => r['status'] == status).length;
