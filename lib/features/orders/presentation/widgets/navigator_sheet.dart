import 'package:flutter/material.dart';
import 'package:menu_courier_app/core/di/injection.dart';
import 'package:menu_courier_app/core/services/external_app_launcher.dart';
import 'package:menu_courier_app/features/orders/domain/entities/geo_point.dart';

/// "Yo'nalish" — navigator tanlanadi va manzilgacha marshrut ochiladi.
Future<void> showNavigatorSheet(BuildContext context, GeoPoint destination) {
  final messenger = ScaffoldMessenger.of(context);
  final launcher = getIt<ExternalAppLauncher>();

  Future<void> open(BuildContext sheetContext, NavigatorApp app) async {
    Navigator.of(sheetContext).pop();
    final opened = await launcher.openNavigator(
      app,
      lat: destination.latitude,
      lng: destination.longitude,
    );
    if (!opened) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Xarita ilovasini ochib bo\'lmadi.')),
        );
    }
  }

  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.navigation_outlined),
            title: const Text('Yandex Xaritalar'),
            onTap: () => open(sheetContext, NavigatorApp.yandex),
          ),
          ListTile(
            leading: const Icon(Icons.map_outlined),
            title: const Text('Google Maps'),
            onTap: () => open(sheetContext, NavigatorApp.google),
          ),
          const SizedBox(height: 8),
        ],
      ),
    ),
  );
}
