part of 'order_detail_cubit.dart';

enum OrderDetailStatus { loading, success, failure }

final class OrderDetailState extends Equatable {
  const OrderDetailState({
    this.status = OrderDetailStatus.loading,
    this.order,
    this.isPickingUp = false,
    this.pickupTick = 0,
    this.errorMessage,
  });

  final OrderDetailStatus status;
  final CourierOrder? order;
  final bool isPickingUp;

  /// Muvaffaqiyatli "Olib ketdim" da oshadi — UI snackbar ko'rsatadi.
  final int pickupTick;
  final String? errorMessage;

  OrderDetailState copyWith({
    OrderDetailStatus? status,
    CourierOrder? order,
    bool? isPickingUp,
    int? pickupTick,
    String? errorMessage,
  }) => OrderDetailState(
    status: status ?? this.status,
    order: order ?? this.order,
    isPickingUp: isPickingUp ?? this.isPickingUp,
    pickupTick: pickupTick ?? this.pickupTick,
    // `??` yo'q — xato keyingi state'da tozalanishi kerak
    errorMessage: errorMessage,
  );

  @override
  List<Object?> get props => [
    status,
    order,
    isPickingUp,
    pickupTick,
    errorMessage,
  ];
}
