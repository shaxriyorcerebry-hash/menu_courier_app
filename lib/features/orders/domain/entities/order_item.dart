import 'package:equatable/equatable.dart';

/// Buyurtma tarkibidagi set va uning soni.
final class OrderItem extends Equatable {
  const OrderItem({
    required this.setSlot,
    required this.name,
    required this.qty,
  });

  final int setSlot;
  final String name;
  final int qty;

  @override
  List<Object?> get props => [setSlot, name, qty];
}
