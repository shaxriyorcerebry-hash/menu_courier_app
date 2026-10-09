import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:menu_courier_app/core/services/external_app_launcher.dart';

void main() {
  test('Yandex: avval ilova sxemasi, keyin https', () {
    final uris = navigatorUris(
      NavigatorApp.yandex,
      lat: 41.3,
      lng: 69.25,
      platform: TargetPlatform.android,
    );
    expect(uris.first.scheme, 'yandexmaps');
    expect(uris.last.scheme, 'https');
    expect(uris.last.toString(), contains('rtext=~41.3,69.25'));
  });

  test('Google Android: navigation → geo: → https', () {
    final uris = navigatorUris(
      NavigatorApp.google,
      lat: 41.3,
      lng: 69.25,
      platform: TargetPlatform.android,
    );
    expect(uris.map((u) => u.scheme), ['google.navigation', 'geo', 'https']);
  });

  test('Google iOS: comgooglemaps → https', () {
    final uris = navigatorUris(
      NavigatorApp.google,
      lat: 41.3,
      lng: 69.25,
      platform: TargetPlatform.iOS,
    );
    expect(uris.map((u) => u.scheme), ['comgooglemaps', 'https']);
    expect(uris.last.queryParameters['destination'], '41.3,69.25');
  });
}
