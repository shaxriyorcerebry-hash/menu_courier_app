import 'package:flutter/material.dart';
import 'package:menu_courier_app/core/utils/money.dart';
import 'package:menu_courier_app/features/orders/domain/entities/courier_order.dart';
import 'package:menu_courier_app/features/orders/domain/entities/order_enums.dart';
import 'package:menu_courier_app/features/orders/presentation/widgets/order_labels.dart';

/// Skanerlangan buyurtma: katta raqam (qopdagi idish bilan solishtirish uchun)
/// va to'lov bo'yicha aniq ko'rsatma.
class ScanResultView extends StatelessWidget {
  const ScanResultView({
    required this.order,
    required this.isDelivering,
    required this.onDeliver,
    required this.onRescan,
    super.key,
  });

  final CourierOrder order;
  final bool isDelivering;
  final VoidCallback onDeliver;
  final VoidCallback onRescan;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final payColor = order.paymentType.color;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            children: [
              Text(
                'Buyurtma raqami',
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  order.number,
                  key: const Key('scan-order-number'),
                  style: theme.textTheme.displayLarge?.copyWith(
                    fontWeight: FontWeight.w900,
                    letterSpacing: 4,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: payColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: payColor, width: 2),
                ),
                child: Column(
                  children: [
                    Text(
                      order.paymentType.emoji,
                      style: const TextStyle(fontSize: 44),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      order.paymentInstruction,
                      key: const Key('payment-instruction'),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: payColor,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    // Kartada summa ham kerak — chekdagi summa bilan solishtiriladi
                    if (order.paymentType == PaymentType.cardTransfer) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Summa: ${formatSum(order.total)}',
                        style: theme.textTheme.titleMedium,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 20),
              _Line(icon: Icons.location_on_outlined, text: order.addressNote),
              const SizedBox(height: 8),
              _Line(
                icon: Icons.lunch_dining_outlined,
                text: order.itemsSummary,
              ),
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FilledButton.icon(
                  onPressed: isDelivering ? null : onDeliver,
                  icon: isDelivering
                      ? const SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(strokeWidth: 2.4),
                        )
                      : const Icon(Icons.check_circle_outline),
                  label: Text(isDelivering ? 'Yuborilmoqda...' : 'Topshirildi'),
                ),
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: isDelivering ? null : onRescan,
                  icon: const Icon(Icons.qr_code_scanner),
                  label: const Text('Boshqa QR skanerlash'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: theme.colorScheme.onSurfaceVariant),
        const SizedBox(width: 8),
        Expanded(child: Text(text, style: theme.textTheme.bodyLarge)),
      ],
    );
  }
}
