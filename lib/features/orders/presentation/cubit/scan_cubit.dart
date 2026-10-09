import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:menu_courier_app/features/orders/domain/entities/courier_order.dart';
import 'package:menu_courier_app/features/orders/domain/repositories/courier_orders_repository.dart';

part 'scan_state.dart';

class ScanCubit extends Cubit<ScanState> {
  ScanCubit(this._repository) : super(const ScanState());

  final CourierOrdersRepository _repository;

  /// Kamera bir QR'ni ketma-ket bir necha marta beradi — faqat birinchisi.
  Future<void> submit(String rawToken) async {
    final token = rawToken.trim();
    if (token.isEmpty || state.status != ScanStatus.scanning) return;
    emit(const ScanState(status: ScanStatus.checking));
    final result = await _repository.scan(token);
    if (isClosed) return;
    result.match(
      (failure) => emit(ScanState(errorMessage: failure.message)),
      (order) => emit(ScanState(status: ScanStatus.found, order: order)),
    );
  }

  Future<void> deliver() async {
    final order = state.order;
    if (order == null || state.status != ScanStatus.found) return;
    emit(state.copyWith(status: ScanStatus.delivering));
    final result = await _repository.deliver(order.id);
    if (isClosed) return;
    result.match(
      (failure) => emit(
        state.copyWith(status: ScanStatus.found, errorMessage: failure.message),
      ),
      (delivered) =>
          emit(state.copyWith(status: ScanStatus.delivered, order: delivered)),
    );
  }

  void rescan() => emit(const ScanState());
}
