part of 'orders_cubit.dart';

enum OrdersStatus { initial, loading, success, failure }

final class OrdersState extends Equatable {
  const OrdersState({
    this.status = OrdersStatus.initial,
    this.orders = const [],
    this.selectedIds = const {},
    this.isPickingUp = false,
    this.pickupTick = 0,
    this.pickedUpCount = 0,
    this.errorMessage,
  });

  final OrdersStatus status;
  final List<CourierOrder> orders;

  /// "Tayyor" tabida belgilangan buyurtmalar (bulk "Olib ketdim").
  final Set<int> selectedIds;
  final bool isPickingUp;

  /// Muvaffaqiyatli pickup'da oshadi — UI snackbar va tab almashtiradi.
  final int pickupTick;
  final int pickedUpCount;
  final String? errorMessage;

  List<CourierOrder> get ready =>
      orders.where((o) => o.status == OrderStatus.ready).toList();
  List<CourierOrder> get onTheWay =>
      orders.where((o) => o.status == OrderStatus.onTheWay).toList();

  OrdersState copyWith({
    OrdersStatus? status,
    List<CourierOrder>? orders,
    Set<int>? selectedIds,
    bool? isPickingUp,
    int? pickupTick,
    int? pickedUpCount,
    String? errorMessage,
  }) => OrdersState(
    status: status ?? this.status,
    orders: orders ?? this.orders,
    selectedIds: selectedIds ?? this.selectedIds,
    isPickingUp: isPickingUp ?? this.isPickingUp,
    pickupTick: pickupTick ?? this.pickupTick,
    pickedUpCount: pickedUpCount ?? this.pickedUpCount,
    // `??` yo'q — xato keyingi state'da tozalanishi kerak
    errorMessage: errorMessage,
  );

  @override
  List<Object?> get props => [
    status,
    orders,
    selectedIds,
    isPickingUp,
    pickupTick,
    pickedUpCount,
    errorMessage,
  ];
}
