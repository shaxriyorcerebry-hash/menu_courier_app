import 'package:flutter/material.dart';
import 'package:menu_courier_app/features/orders/domain/entities/courier_order.dart';
import 'package:menu_courier_app/features/orders/presentation/widgets/order_labels.dart';

class PaymentBadge extends StatelessWidget {
  const PaymentBadge({required this.order, super.key});

  final CourierOrder order;

  @override
  Widget build(BuildContext context) {
    final color = order.paymentType.color;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(
        order.paymentBadge,
        style: Theme.of(context).textTheme.labelLarge
            ?.copyWith(color: color, fontWeight: FontWeight.w700),
      ),
    );
  }
}
