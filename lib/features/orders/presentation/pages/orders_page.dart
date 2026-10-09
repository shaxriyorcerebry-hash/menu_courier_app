import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:menu_courier_app/app/router/app_routes.dart';
import 'package:menu_courier_app/core/di/injection.dart';
import 'package:menu_courier_app/core/widgets/app_error_view.dart';
import 'package:menu_courier_app/core/widgets/app_loading.dart';
import 'package:menu_courier_app/core/widgets/confirm_dialog.dart';
import 'package:menu_courier_app/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:menu_courier_app/features/orders/domain/entities/courier_order.dart';
import 'package:menu_courier_app/features/orders/presentation/cubit/orders_cubit.dart';
import 'package:menu_courier_app/features/orders/presentation/widgets/order_card.dart';

class OrdersPage extends StatelessWidget {
  const OrdersPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<OrdersCubit>(
    create: (_) => getIt<OrdersCubit>()..load(),
    child: const _OrdersView(),
  );
}

enum _MenuAction { logout }

class _OrdersView extends StatefulWidget {
  const _OrdersView();

  @override
  State<_OrdersView> createState() => _OrdersViewState();
}

class _OrdersViewState extends State<_OrdersView>
    with SingleTickerProviderStateMixin {
  static const int _readyTab = 0;
  static const int _onTheWayTab = 1;

  late final TabController _tabs = TabController(length: 2, vsync: this)
    // Pastki "Olib ketdim" paneli faqat "Tayyor" tabida
    ..addListener(() => setState(() {}));

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  /// Ichki ekranda holat o'zgargan bo'lishi mumkin — qaytganda yangilanadi.
  Future<void> _pushAndRefresh(String location) async {
    final cubit = context.read<OrdersCubit>();
    await context.push<void>(location);
    if (!mounted) return;
    await cubit.load(silent: true);
  }

  Future<void> _confirmLogout() async {
    final auth = context.read<AuthCubit>();
    final confirmed = await showConfirmDialog(
      context,
      title: 'Chiqish',
      message: 'Hisobdan chiqasizmi?',
      confirmLabel: 'Ha, chiqish',
      cancelLabel: 'Yo\'q',
    );
    // Router redirect o'zi /login ga olib o'tadi
    if (confirmed) await auth.logout();
  }

  void _onStateChanged(BuildContext context, OrdersState state) {
    final messenger = ScaffoldMessenger.of(context);
    final message = state.errorMessage;
    if (message != null) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    }
  }

  void _onPickedUp(BuildContext context, OrdersState state) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${state.pickedUpCount} ta buyurtma yo\'lga chiqdi'),
        ),
      );
    _tabs.animateTo(_onTheWayTab);
  }

  @override
  Widget build(BuildContext context) {
    final user = context.select((AuthCubit c) => c.state.user);
    final state = context.watch<OrdersCubit>().state;
    final cubit = context.read<OrdersCubit>();
    final showPickupBar =
        _tabs.index == _readyTab && state.selectedIds.isNotEmpty;

    return MultiBlocListener(
      listeners: [
        BlocListener<OrdersCubit, OrdersState>(
          listenWhen: (p, c) =>
              c.errorMessage != null && p.errorMessage != c.errorMessage,
          listener: _onStateChanged,
        ),
        BlocListener<OrdersCubit, OrdersState>(
          listenWhen: (p, c) => p.pickupTick != c.pickupTick,
          listener: _onPickedUp,
        ),
      ],
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Buyurtmalar'),
          actions: [
            IconButton(
              tooltip: 'Yangilash',
              onPressed: state.status == OrdersStatus.loading
                  ? null
                  : () => cubit.load(silent: true),
              icon: const Icon(Icons.refresh),
            ),
            PopupMenuButton<_MenuAction>(
              tooltip: 'Menyu',
              icon: const Icon(Icons.account_circle_outlined),
              // onSelected — menyu yopilgandan keyin, dialog shundan so'ng ochiladi
              onSelected: (action) => switch (action) {
                _MenuAction.logout => _confirmLogout(),
              },
              itemBuilder: (context) => [
                PopupMenuItem<_MenuAction>(
                  enabled: false,
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.delivery_dining),
                    title: Text(user?.fullName ?? ''),
                    subtitle: Text(user?.username ?? ''),
                  ),
                ),
                const PopupMenuDivider(),
                const PopupMenuItem<_MenuAction>(
                  value: _MenuAction.logout,
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.logout),
                    title: Text('Chiqish'),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 4),
          ],
          bottom: TabBar(
            controller: _tabs,
            tabs: [
              Tab(text: 'Tayyor (${state.ready.length})'),
              Tab(text: 'Yo\'lda (${state.onTheWay.length})'),
            ],
          ),
        ),
        body: switch (state.status) {
          OrdersStatus.initial || OrdersStatus.loading => const AppLoading(
            message: 'Buyurtmalar yuklanmoqda...',
          ),
          OrdersStatus.failure => AppErrorView(
            message: state.errorMessage ?? 'Xatolik yuz berdi.',
            onRetry: cubit.load,
          ),
          OrdersStatus.success => TabBarView(
            controller: _tabs,
            children: [
              _OrderList(
                orders: state.ready,
                emptyText: 'Tayyor buyurtmalar yo\'q',
                selectable: true,
                onOpen: (o) => _pushAndRefresh(AppRoutes.order(o.id)),
              ),
              _OrderList(
                orders: state.onTheWay,
                emptyText: 'Yo\'ldagi buyurtmalar yo\'q',
                selectable: false,
                onOpen: (o) => _pushAndRefresh(AppRoutes.order(o.id)),
              ),
            ],
          ),
        },
        floatingActionButton: showPickupBar
            ? null
            : FloatingActionButton.extended(
                heroTag: null,
                onPressed: () => _pushAndRefresh(AppRoutes.scan),
                icon: const Icon(Icons.qr_code_scanner),
                label: const Text('QR skanerlash'),
              ),
        bottomNavigationBar: showPickupBar ? const _PickupBar() : null,
      ),
    );
  }
}

class _OrderList extends StatelessWidget {
  const _OrderList({
    required this.orders,
    required this.emptyText,
    required this.selectable,
    required this.onOpen,
  });

  final List<CourierOrder> orders;
  final String emptyText;
  final bool selectable;
  final ValueChanged<CourierOrder> onOpen;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<OrdersCubit>();
    final selected = context.select((OrdersCubit c) => c.state.selectedIds);

    return RefreshIndicator(
      onRefresh: () => cubit.load(silent: true),
      child: orders.isEmpty
          // Bo'sh holatda ham pastga tortib yangilash ishlashi uchun scrollable
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                const SizedBox(height: 120),
                Icon(
                  Icons.inbox_outlined,
                  size: 56,
                  color: Theme.of(context).colorScheme.outline,
                ),
                const SizedBox(height: 12),
                Text(emptyText, textAlign: TextAlign.center),
              ],
            )
          : ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              // Pastda FAB / panel kartani yopmasin
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
              itemCount: orders.length + (selectable ? 1 : 0),
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                if (selectable && index == 0) {
                  return _SelectionHeader(
                    selectedCount: selected.length,
                    total: orders.length,
                  );
                }
                final order = orders[selectable ? index - 1 : index];
                return OrderCard(
                  key: ValueKey(order.id),
                  order: order,
                  onTap: () => onOpen(order),
                  selected: selected.contains(order.id),
                  onSelectedChanged: selectable
                      ? (_) => cubit.toggleSelection(order.id)
                      : null,
                );
              },
            ),
    );
  }
}

class _SelectionHeader extends StatelessWidget {
  const _SelectionHeader({required this.selectedCount, required this.total});

  final int selectedCount;
  final int total;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<OrdersCubit>();
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(
          child: Text(
            selectedCount == 0
                ? 'Olib ketganlaringizni belgilang'
                : '$selectedCount ta tanlandi',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        if (selectedCount > 0)
          TextButton(
            onPressed: cubit.clearSelection,
            child: const Text('Bekor qilish'),
          ),
        if (selectedCount < total)
          TextButton(
            onPressed: cubit.selectAllReady,
            child: const Text('Hammasi'),
          ),
      ],
    );
  }
}

class _PickupBar extends StatelessWidget {
  const _PickupBar();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<OrdersCubit>().state;
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surface,
      elevation: 8,
      shadowColor: Colors.black26,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: FilledButton.icon(
            key: const Key('pickup-button'),
            onPressed: state.isPickingUp
                ? null
                : context.read<OrdersCubit>().pickupSelected,
            icon: state.isPickingUp
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2.4),
                  )
                : const Icon(Icons.delivery_dining),
            label: Text(
              state.isPickingUp
                  ? 'Yuborilmoqda...'
                  : 'Olib ketdim (${state.selectedIds.length})',
            ),
          ),
        ),
      ),
    );
  }
}
