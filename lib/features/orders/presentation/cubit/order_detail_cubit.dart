import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:menu_courier_app/features/orders/domain/entities/courier_order.dart';
import 'package:menu_courier_app/features/orders/domain/repositories/courier_orders_repository.dart';

part 'order_detail_state.dart';

class OrderDetailCubit extends Cubit<OrderDetailState> {
  OrderDetailCubit(this._repository) : super(const OrderDetailState());

  final CourierOrdersRepository _repository;

  Future<void> load(int id, {bool silent = false}) async {
    if (!silent) emit(state.copyWith(status: OrderDetailStatus.loading));
    final result = await _repository.getOrder(id);
    if (isClosed) return;
    result.match(
      (failure) => emit(
        state.copyWith(
          status: state.order != null && silent
              ? OrderDetailStatus.success
              : OrderDetailStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      (order) =>
          emit(state.copyWith(status: OrderDetailStatus.success, order: order)),
    );
  }

  /// Bitta buyurtma uchun "Olib ketdim" — o'sha bulk endpoint.
  Future<void> pickup() async {
    final order = state.order;
    if (order == null || !order.canPickUp || state.isPickingUp) return;
    emit(state.copyWith(isPickingUp: true));
    final result = await _repository.pickup([order.id]);
    if (isClosed) return;
    await result.match<Future<void>>(
      (failure) async {
        emit(state.copyWith(isPickingUp: false, errorMessage: failure.message));
        // Holat boshqa joyda o'zgargan bo'lishi mumkin — yangilab qo'yamiz
        await load(order.id, silent: true);
      },
      (picked) async => emit(
        state.copyWith(
          isPickingUp: false,
          order: picked.firstOrNull,
          pickupTick: state.pickupTick + 1,
        ),
      ),
    );
  }
}
