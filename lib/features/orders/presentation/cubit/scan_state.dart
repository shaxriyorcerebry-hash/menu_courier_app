part of 'scan_cubit.dart';

/// scanning → checking → found → delivering → delivered.
/// Xato bo'lsa `scanning` ga qaytadi (xabar bilan) — kuryer qayta skanerlaydi.
enum ScanStatus { scanning, checking, found, delivering, delivered }

final class ScanState extends Equatable {
  const ScanState({
    this.status = ScanStatus.scanning,
    this.order,
    this.errorMessage,
  });

  final ScanStatus status;
  final CourierOrder? order;
  final String? errorMessage;

  bool get showsCamera =>
      status == ScanStatus.scanning || status == ScanStatus.checking;

  ScanState copyWith({
    ScanStatus? status,
    CourierOrder? order,
    String? errorMessage,
  }) => ScanState(
    status: status ?? this.status,
    order: order ?? this.order,
    // `??` yo'q — xato keyingi state'da tozalanishi kerak
    errorMessage: errorMessage,
  );

  @override
  List<Object?> get props => [status, order, errorMessage];
}
