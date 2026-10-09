import 'package:equatable/equatable.dart';

/// Xarita paketiga bog'liq bo'lmagan koordinata (domain sof Dart).
final class GeoPoint extends Equatable {
  const GeoPoint(this.latitude, this.longitude);

  final double latitude;
  final double longitude;

  @override
  List<Object?> get props => [latitude, longitude];
}
