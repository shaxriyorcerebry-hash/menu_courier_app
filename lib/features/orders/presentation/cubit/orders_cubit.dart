import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:menu_courier_app/core/error/failures.dart';
import 'package:menu_courier_app/features/orders/domain/entities/courier_order.dart';
import 'package:menu_courier_app/features/orders/domain/entities/order_enums.dart';
import 'package:menu_courier_app/features/orders/domain/repositories/courier_orders_repository.dart';

part 'orders_state.dart';

class OrdersCubit extends Cubit<OrdersState> {
  OrdersCubit(this._repository) : super(const OrdersState());

  final CourierOrdersRepository _repository;

  /// [silent] — ro'yxat ko'rinib turadi (pull-to-refresh, ekranga qaytish).
  Future<void> load({bool silent = false}) async {
    if (!silent || state.status != OrdersStatus.success) {
      emit(state.copyWith(status: OrdersStatus.loading));
    }
    final result = await _repository.getActiveOrders();
    if (isClosed) return;
    result.match(
      (failure) => emit(
        state.copyWith(
          // Ro'yxat bor bo'lsa uni yo'qotmaymiz — faqat xabar
          status: state.status == OrdersStatus.success && silent
              ? OrdersStatus.success
              : OrdersStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      (orders) => emit(
        state.copyWith(
          status: OrdersStatus.success,
          orders: orders,
          selectedIds: _stillReady(state.selectedIds, orders),
        ),
      ),
    );
  }

  void toggleSelection(int id) {
    final order = state.orders.where((o) => o.id == id).firstOrNull;
    if (order == null || !order.canPickUp || state.isPickingUp) return;
    final selected = Set.of(state.selectedIds);
    if (!selected.remove(id)) selected.add(id);
    emit(state.copyWith(selectedIds: selected));
  }

  void selectAllReady() {
    if (state.isPickingUp) return;
    emit(state.copyWith(selectedIds: {for (final o in state.ready) o.id}));
  }

  void clearSelection() => emit(state.copyWith(selectedIds: const {}));

  /// Belgilanganlar bitta so'rovda `on_the_way` ga o'tadi.
  Future<void> pickupSelected() async {
    final ids = state.selectedIds.toList();
    if (ids.isEmpty || state.isPickingUp) return;
    emit(state.copyWith(isPickingUp: true));
    final result = await _repository.pickup(ids);
    if (isClosed) return;
    await result.match<Future<void>>(
      (failure) async {
        if (failure is! ConflictFailure) {
          emit(
            state.copyWith(isPickingUp: false, errorMessage: failure.message),
          );
          return;
        }
        // 409 — ro'yxat eskirgan: yangisini olib, tanlovni tozalaymiz
        final fresh = await _repository.getActiveOrders();
        if (isClosed) return;
        emit(
          state.copyWith(
            isPickingUp: false,
            orders: fresh.getOrElse((_) => state.orders),
            selectedIds: const {},
            errorMessage: failure.message,
          ),
        );
      },
      (picked) async {
        final updated = {for (final o in picked) o.id: o};
        emit(
          state.copyWith(
            isPickingUp: false,
            orders: [for (final o in state.orders) updated[o.id] ?? o],
            selectedIds: const {},
            pickupTick: state.pickupTick + 1,
            pickedUpCount: picked.length,
          ),
        );
      },
    );
  }

  static Set<int> _stillReady(Set<int> selected, List<CourierOrder> orders) {
    if (selected.isEmpty) return selected;
    final readyIds = {
      for (final o in orders)
        if (o.canPickUp) o.id,
    };
    return selected.intersection(readyIds);
  }
}
