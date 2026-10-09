import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:menu_courier_app/core/di/injection.dart';
import 'package:menu_courier_app/core/widgets/confirm_dialog.dart';
import 'package:menu_courier_app/features/orders/presentation/cubit/scan_cubit.dart';
import 'package:menu_courier_app/features/orders/presentation/widgets/qr_scanner.dart';
import 'package:menu_courier_app/features/orders/presentation/widgets/scan_result_view.dart';

/// Mijozning QR kodi → buyurtma → "Topshirildi".
///
/// TODO(Q5): mijoz QR ko'rsata olmasa (telefon o'chgan va h.k.) qo'lda
/// tasdiqlash yo'li — lead qarori kutilmoqda. Qaror bo'lmaguncha fallback yo'q.
class ScanPage extends StatelessWidget {
  const ScanPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<ScanCubit>(
    create: (_) => getIt<ScanCubit>(),
    child: const _ScanView(),
  );
}

class _ScanView extends StatelessWidget {
  const _ScanView();

  Future<void> _confirmDeliver(BuildContext context) async {
    final cubit = context.read<ScanCubit>();
    final confirmed = await showConfirmDialog(
      context,
      title: 'Topshirishni tasdiqlang',
      message: 'Yetkazildi va to\'lov olindi?',
      confirmLabel: 'Ha, topshirildi',
      cancelLabel: 'Yo\'q',
    );
    if (confirmed) await cubit.deliver();
  }

  void _onStateChanged(BuildContext context, ScanState state) {
    final messenger = ScaffoldMessenger.of(context);
    final order = state.order;
    if (state.status == ScanStatus.delivered && order != null) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text('№${order.number} topshirildi')));
      context.pop();
      return;
    }
    // Skaner xatosi kamera ustida banner bo'lib turadi — snackbar faqat natija ekranida
    final message = state.errorMessage;
    if (message != null && state.status == ScanStatus.found) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ScanCubit, ScanState>(
      listenWhen: (p, c) =>
          p.status != c.status ||
          c.errorMessage != null && p.errorMessage != c.errorMessage,
      listener: _onStateChanged,
      buildWhen: (p, c) => p.showsCamera != c.showsCamera || !c.showsCamera,
      builder: (context, state) {
        final order = state.order;
        if (!state.showsCamera && order != null) {
          final cubit = context.read<ScanCubit>();
          return Scaffold(
            appBar: AppBar(title: const Text('Buyurtma topildi')),
            body: ScanResultView(
              order: order,
              isDelivering: state.status != ScanStatus.found,
              onDeliver: () => _confirmDeliver(context),
              onRescan: cubit.rescan,
            ),
          );
        }
        return Scaffold(
          appBar: AppBar(title: const Text('QR skanerlash')),
          body: Column(
            children: [
              const Expanded(child: _ScannerArea()),
              if (kDebugMode) const _DebugTokenField(),
            ],
          ),
        );
      },
    );
  }
}

class _ScannerArea extends StatelessWidget {
  const _ScannerArea();

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ScanCubit>();
    final state = context.watch<ScanCubit>().state;
    final error = state.errorMessage;
    return Stack(
      fit: StackFit.expand,
      children: [
        ColoredBox(
          color: Colors.black,
          child: getIt<QrScannerFactory>().build(
            context,
            onScanned: cubit.submit,
          ),
        ),
        Positioned(
          left: 16,
          right: 16,
          bottom: 16,
          child: error != null
              ? _Banner(
                  key: const Key('scan-error'),
                  text: error,
                  isError: true,
                )
              : _Banner(
                  text: state.status == ScanStatus.checking
                      ? 'Tekshirilmoqda...'
                      : 'Mijozning QR kodini ramkaga to\'g\'rilang',
                ),
        ),
      ],
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({required this.text, this.isError = false, super.key});

  final String text;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fg = isError ? scheme.onErrorContainer : scheme.onInverseSurface;
    return Material(
      color: isError ? scheme.errorContainer : scheme.inverseSurface,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Icon(isError ? Icons.error_outline : Icons.qr_code_2, color: fg),
            const SizedBox(width: 10),
            Expanded(
              child: Text(text, style: TextStyle(color: fg)),
            ),
          ],
        ),
      ),
    );
  }
}

/// Faqat debug build: simulyatorda kamera yo'q — tokenni qo'lda kiritib
/// oqimni tekshirish uchun. Release'da ko'rinmaydi.
class _DebugTokenField extends StatefulWidget {
  const _DebugTokenField();

  @override
  State<_DebugTokenField> createState() => _DebugTokenFieldState();
}

class _DebugTokenFieldState extends State<_DebugTokenField> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    FocusManager.instance.primaryFocus?.unfocus();
    context.read<ScanCubit>().submit(_controller.text);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: TextField(
          controller: _controller,
          autocorrect: false,
          onSubmitted: (_) => _submit(),
          decoration: InputDecoration(
            labelText: 'QR token (debug)',
            prefixIcon: const Icon(Icons.bug_report_outlined),
            suffixIcon: IconButton(
              tooltip: 'Tokenni yuborish',
              icon: const Icon(Icons.send),
              onPressed: _submit,
            ),
          ),
        ),
      ),
    );
  }
}
