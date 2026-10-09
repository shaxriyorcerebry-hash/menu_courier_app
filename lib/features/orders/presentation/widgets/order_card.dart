import 'package:flutter/material.dart';
import 'package:menu_courier_app/features/orders/domain/entities/courier_order.dart';
import 'package:menu_courier_app/features/orders/domain/entities/order_enums.dart';
import 'package:menu_courier_app/features/orders/presentation/widgets/order_labels.dart';
import 'package:menu_courier_app/features/orders/presentation/widgets/payment_badge.dart';

class OrderCard extends StatelessWidget {
  const OrderCard({
    required this.order,
    required this.onTap,
    this.selected = false,
    this.onSelectedChanged,
    super.key,
  });

  final CourierOrder order;
  final VoidCallback onTap;
  final bool selected;

  /// `null` — tanlash yo'q ("Yo'lda" tabida).
  final ValueChanged<bool>? onSelectedChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final onSelected = onSelectedChanged;

    return Card(
      color: selected ? scheme.primaryContainer : null,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.fromLTRB(onSelected == null ? 16 : 4, 12, 16, 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (onSelected != null)
                Checkbox(
                  key: Key('select-${order.id}'),
                  value: selected,
                  onChanged: (v) => onSelected(v ?? false),
                ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        // Raqam — kuryer qopdagi idishni shu bo'yicha topadi
                        Text(
                          order.number,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.5,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        if (order.type == OrderType.package) ...[
                          const SizedBox(width: 8),
                          Icon(
                            Icons.inventory_2_outlined,
                            size: 18,
                            color: scheme.onSurfaceVariant,
                            semanticLabel: 'Paket',
                          ),
                        ],
                        const Spacer(),
                        PaymentBadge(order: order),
                      ],
                    ),
                    const SizedBox(height: 8),
                    _IconLine(
                      icon: Icons.location_on_outlined,
                      text: order.addressNote.isEmpty
                          ? 'Izoh yo\'q'
                          : order.addressNote,
                    ),
                    const SizedBox(height: 4),
                    _IconLine(
                      icon: Icons.lunch_dining_outlined,
                      text: order.itemsSummary,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _IconLine extends StatelessWidget {
  const _IconLine({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSurfaceVariant;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodyMedium?.copyWith(color: color),
          ),
        ),
      ],
    );
  }
}
