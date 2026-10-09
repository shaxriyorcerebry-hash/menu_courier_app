import 'package:flutter/material.dart';
import 'package:menu_courier_app/core/di/injection.dart';
import 'package:menu_courier_app/core/services/external_app_launcher.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

/// Kamera abstraksiyasi — widget testlarda soxta skaner skanerlangan
/// qiymatni to'g'ridan-to'g'ri beradi (flutter_test'da kamera yo'q).
abstract interface class QrScannerFactory {
  Widget build(BuildContext context, {required ValueChanged<String> onScanned});
}

class CameraQrScannerFactory implements QrScannerFactory {
  const CameraQrScannerFactory();

  @override
  Widget build(
    BuildContext context, {
    required ValueChanged<String> onScanned,
  }) => CameraQrScanner(onScanned: onScanned);
}

class CameraQrScanner extends StatefulWidget {
  const CameraQrScanner({required this.onScanned, super.key});

  final ValueChanged<String> onScanned;

  @override
  State<CameraQrScanner> createState() => _CameraQrScannerState();
}

class _CameraQrScannerState extends State<CameraQrScanner> {
  // noDuplicates — bitta QR kamerada turganda so'rov qayta-qayta ketmaydi
  final _controller = MobileScannerController(
    formats: const [BarcodeFormat.qrCode],
    detectionSpeed: DetectionSpeed.noDuplicates,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    for (final barcode in capture.barcodes) {
      final value = barcode.rawValue;
      if (value != null && value.trim().isNotEmpty) {
        widget.onScanned(value);
        return;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        MobileScanner(
          controller: _controller,
          onDetect: _onDetect,
          errorBuilder: (context, error) =>
              error.errorCode == MobileScannerErrorCode.permissionDenied
              ? const CameraPermissionDeniedView()
              : _CameraErrorView(error: error),
        ),
        const IgnorePointer(child: _ScanFrame()),
        Positioned(
          right: 16,
          top: 16,
          child: _TorchButton(controller: _controller),
        ),
      ],
    );
  }
}

class _TorchButton extends StatelessWidget {
  const _TorchButton({required this.controller});

  final MobileScannerController controller;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<MobileScannerState>(
      valueListenable: controller,
      builder: (context, state, _) {
        // Chirog'i yo'q qurilma (yoki kamera ishlamayapti) — tugma ko'rinmaydi
        if (!state.isRunning || state.torchState == TorchState.unavailable) {
          return const SizedBox.shrink();
        }
        final isOn = state.torchState == TorchState.on;
        return IconButton.filledTonal(
          tooltip: isOn ? 'Chiroqni o\'chirish' : 'Chiroqni yoqish',
          iconSize: 28,
          onPressed: controller.toggleTorch,
          icon: Icon(isOn ? Icons.flash_on : Icons.flash_off),
        );
      },
    );
  }
}

/// QR'ni qayerga to'g'rilash kerakligini ko'rsatuvchi ramka.
class _ScanFrame extends StatelessWidget {
  const _ScanFrame();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: FractionallySizedBox(
        widthFactor: 0.68,
        child: AspectRatio(
          aspectRatio: 1,
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: Border.all(color: Colors.white, width: 3),
              borderRadius: BorderRadius.circular(24),
            ),
          ),
        ),
      ),
    );
  }
}

/// Kamera ruxsati berilmagan — qayerdan yoqishni tushuntiramiz.
class CameraPermissionDeniedView extends StatelessWidget {
  const CameraPermissionDeniedView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final launcher = getIt<ExternalAppLauncher>();
    return ColoredBox(
      color: theme.colorScheme.surface,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.no_photography_outlined,
                size: 56,
                color: theme.colorScheme.error,
              ),
              const SizedBox(height: 12),
              Text(
                'Kameraga ruxsat berilmagan',
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Text(
                'QR kodni skanerlash uchun kamera kerak. '
                'Sozlamalarni ochib, "Kuryer" ilovasiga kamera ruxsatini yoqing.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              if (launcher.canOpenAppSettings) ...[
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: launcher.openAppSettings,
                  icon: const Icon(Icons.settings_outlined),
                  label: const Text('Sozlamalarni ochish'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _CameraErrorView extends StatelessWidget {
  const _CameraErrorView({required this.error});

  final MobileScannerException error;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final details = error.errorDetails?.message;
    return ColoredBox(
      color: theme.colorScheme.surface,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            details == null
                ? 'Kamerani ishga tushirib bo\'lmadi.'
                : 'Kamerani ishga tushirib bo\'lmadi: $details',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge,
          ),
        ),
      ),
    );
  }
}
