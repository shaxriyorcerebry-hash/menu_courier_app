import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:menu_courier_app/app/router/app_routes.dart';
import 'package:menu_courier_app/core/di/injection.dart';
import 'package:menu_courier_app/core/utils/money.dart';
import 'package:menu_courier_app/core/widgets/app_error_view.dart';
import 'package:menu_courier_app/core/widgets/app_loading.dart';
import 'package:menu_courier_app/features/orders/domain/entities/courier_order.dart';
import 'package:menu_courier_app/features/orders/domain/entities/order_enums.dart';
import 'package:menu_courier_app/features/orders/presentation/cubit/order_detail_cubit.dart';
import 'package:menu_courier_app/features/orders/presentation/widgets/navigator_sheet.dart';
import 'package:menu_courier_app/features/orders/presentation/widgets/order_labels.dart';
import 'package:menu_courier_app/features/orders/presentation/widgets/order_map.dart';
import 'package:menu_courier_app/features/orders/presentation/widgets/payment_badge.dart';

class OrderDetailPage extends StatelessWidget {
  const OrderDetailPage({required this.orderId, super.key});

  final int orderId;

  @override
  Widget build(BuildContext context) => BlocProvider<OrderDetailCubit>(
    create: (_) => getIt<OrderDetailCubit>()..load(orderId),
    child: _OrderDetailView(orderId: orderId),
  );
}

class _OrderDetailView extends StatelessWidget {
  const _OrderDetailView({required this.orderId});

  final int orderId;

  Future<void> _scan(BuildContext context) async {
    final cubit = context.read<OrderDetailCubit>();
    await context.push<void>(AppRoutes.scan);
    await cubit.load(orderId, silent: true);
  }

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<OrderDetailCubit, OrderDetailState>(
          listenWhen: (p, c) =>
              c.errorMessage != null &&
              p.errorMessage != c.errorMessage &&
              c.status == OrderDetailStatus.success,
          listener: (context, state) =>
              _showMessage(context, state.errorMessage ?? ''),
        ),
        BlocListener<OrderDetailCubit, OrderDetailState>(
          listenWhen: (p, c) => p.pickupTick != c.pickupTick,
          listener: (context, state) =>
              _showMessage(context, 'Buyurtma yo\'lga chiqdi'),
        ),
      ],
      child: BlocBuilder<OrderDetailCubit, OrderDetailState>(
        builder: (context, state) {
          final order = state.order;
          return Scaffold(
            appBar: AppBar(
              title: Text(order == null ? 'Buyurtma' : '№ ${order.number}'),
            ),
            body: switch (state.status) {
              OrderDetailStatus.loading => const AppLoading(),
              OrderDetailStatus.failure => AppErrorView(
                message: state.errorMessage ?? 'Xatolik yuz berdi.',
                onRetry: () => context.read<OrderDetailCubit>().load(orderId),
              ),
              OrderDetailStatus.success when order != null => _Body(
                order: order,
              ),
              OrderDetailStatus.success => const SizedBox.shrink(),
            },
            bottomNavigationBar: order == null
                ? null
                : _Actions(
                    order: order,
                    isPickingUp: state.isPickingUp,
                    onScan: () => _scan(context),
                  ),
          );
        },
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.order});

  final CourierOrder order;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        SizedBox(
          height: 240,
          child: OrderMap(
            location: order.location,
            tilesEnabled: getIt<MapTilesConfig>().enabled,
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    order.number,
                    key: const Key('detail-order-number'),
                    style: theme.textTheme.displaySmall?.copyWith(
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  const Spacer(),
                  Chip(label: Text(order.status.label)),
                ],
              ),
              if (order.type == OrderType.package)
                Text(
                  'Paket kuni',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              const SizedBox(height: 16),
              _Section(
                icon: Icons.location_on_outlined,
                title: 'Manzil izohi',
                child: Text(
                  order.addressNote.isEmpty ? 'Izoh yo\'q' : order.addressNote,
                  style: theme.textTheme.bodyLarge,
                ),
              ),
              _Section(
                icon: Icons.payments_outlined,
                title: 'To\'lov',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    PaymentBadge(order: order),
                    const SizedBox(height: 6),
                    Text(
                      order.paymentInstruction,
                      style: theme.textTheme.bodyLarge,
                    ),
                  ],
                ),
              ),
              _Section(
                icon: Icons.lunch_dining_outlined,
                title: 'Tarkibi',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final item in order.items)
                      Text(
                        '${item.name} × ${item.qty}',
                        style: theme.textTheme.bodyLarge,
                      ),
                    const SizedBox(height: 4),
                    Text(
                      'Jami: ${formatSum(order.total)}',
                      style: theme.textTheme.titleSmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.icon,
    required this.title,
    required this.child,
  });

  final IconData icon;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 4),
                child,
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Actions extends StatelessWidget {
  const _Actions({
    required this.order,
    required this.isPickingUp,
    required this.onScan,
  });

  final CourierOrder order;
  final bool isPickingUp;
  final VoidCallback onScan;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final primary = switch (order.status) {
      OrderStatus.ready => FilledButton.icon(
        onPressed: isPickingUp ? null : context.read<OrderDetailCubit>().pickup,
        icon: isPickingUp
            ? const SizedBox.square(
                dimension: 20,
                child: CircularProgressIndicator(strokeWidth: 2.4),
              )
            : const Icon(Icons.delivery_dining),
        label: const Text('Olib ketdim'),
      ),
      OrderStatus.onTheWay => FilledButton.icon(
        onPressed: onScan,
        icon: const Icon(Icons.qr_code_scanner),
        label: const Text('QR skanerlash'),
      ),
      _ => null,
    };
    return Material(
      color: scheme.surface,
      elevation: 8,
      shadowColor: Colors.black26,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => showNavigatorSheet(context, order.location),
                  icon: const Icon(Icons.directions),
                  label: const Text('Yo\'nalish'),
                ),
              ),
              if (primary != null) ...[
                const SizedBox(width: 12),
                Expanded(child: primary),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
