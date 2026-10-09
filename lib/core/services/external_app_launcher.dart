import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

/// Kuryer tanlaydigan tashqi navigator.
enum NavigatorApp { yandex, google }

/// Tashqi ilovalarni ochish — testlarda soxtasi bilan almashtiriladi
/// (`url_launcher` platform kanali flutter_test'da ishlamaydi).
abstract interface class ExternalAppLauncher {
  /// Navigatorda [lat], [lng] gacha yo'nalish. Hech biri ochilmasa — `false`.
  Future<bool> openNavigator(
    NavigatorApp app, {
    required double lat,
    required double lng,
  });

  /// Ilova sozlamalari (kamera ruxsati uchun) — faqat iOS'da URL orqali ochiladi.
  bool get canOpenAppSettings;

  Future<bool> openAppSettings();
}

class UrlExternalAppLauncher implements ExternalAppLauncher {
  const UrlExternalAppLauncher();

  @override
  Future<bool> openNavigator(
    NavigatorApp app, {
    required double lat,
    required double lng,
  }) async {
    final candidates = navigatorUris(
      app,
      lat: lat,
      lng: lng,
      platform: defaultTargetPlatform,
    );
    for (final (index, uri) in candidates.indexed) {
      final isWebFallback = index == candidates.length - 1;
      if (await _tryLaunch(uri, isWebFallback: isWebFallback)) return true;
    }
    return false;
  }

  @override
  bool get canOpenAppSettings =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

  @override
  Future<bool> openAppSettings() =>
      _tryLaunch(Uri.parse('app-settings:'), isWebFallback: false);

  static Future<bool> _tryLaunch(Uri uri, {required bool isWebFallback}) async {
    try {
      // Ilova sxemalari brauzerga tushib qolmasin — faqat oxirgi https brauzerda
      return await launchUrl(
        uri,
        mode: isWebFallback
            ? LaunchMode.externalApplication
            : LaunchMode.externalNonBrowserApplication,
      );
    } on Exception {
      // Android: mos activity yo'q (ActivityNotFound) — keyingi variant
      return false;
    }
  }
}

/// Navigator havolalari tartib bilan: avval ilova, oxirida doim https.
@visibleForTesting
List<Uri> navigatorUris(
  NavigatorApp app, {
  required double lat,
  required double lng,
  required TargetPlatform platform,
}) {
  final point = '$lat,$lng';
  return switch (app) {
    NavigatorApp.yandex => [
      Uri.parse('yandexmaps://maps.yandex.ru/?rtext=~$point&rtt=auto'),
      Uri.parse('https://yandex.uz/maps/?rtext=~$point&rtt=auto'),
    ],
    NavigatorApp.google => [
      if (platform == TargetPlatform.android) ...[
        Uri.parse('google.navigation:q=$point&mode=d'),
        // Google Maps yo'q bo'lsa — qurilmadagi istalgan xarita ilovasi
        Uri.parse('geo:$point?q=$point'),
      ],
      if (platform == TargetPlatform.iOS)
        Uri.parse('comgooglemaps://?daddr=$point&directionsmode=driving'),
      Uri.parse(
        'https://www.google.com/maps/dir/?api=1&destination=$point'
        '&travelmode=driving',
      ),
    ],
  };
}
