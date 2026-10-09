import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:menu_courier_app/features/orders/domain/entities/geo_point.dart';

/// Testlarda tile'lar o'chiriladi (flutter_test'da tarmoq yo'q).
class MapTilesConfig {
  const MapTilesConfig({required this.enabled});

  final bool enabled;
}

/// OSM xaritasi + mijoz manzilidagi marker.
class OrderMap extends StatelessWidget {
  const OrderMap({
    required this.location,
    required this.tilesEnabled,
    super.key,
  });

  final GeoPoint location;
  final bool tilesEnabled;

  static const double _pinSize = 48;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final point = LatLng(location.latitude, location.longitude);
    return FlutterMap(
      options: MapOptions(
        initialCenter: point,
        initialZoom: 15,
        minZoom: 4,
        maxZoom: 19,
        interactionOptions: const InteractionOptions(
          flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
        ),
      ),
      children: [
        if (tilesEnabled)
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            // OSM tile qoidasi: ilova identifikatori User-Agent'da
            userAgentPackageName: 'uz.menu.courier',
          ),
        MarkerLayer(
          markers: [
            Marker(
              point: point,
              width: _pinSize,
              height: _pinSize,
              // Pin uchi aynan manzil nuqtasida turadi
              alignment: Alignment.topCenter,
              child: Icon(
                Icons.location_on,
                size: _pinSize,
                color: scheme.error,
                shadows: const [Shadow(blurRadius: 6, color: Colors.black38)],
              ),
            ),
          ],
        ),
        const SimpleAttributionWidget(
          source: Text('OpenStreetMap contributors'),
        ),
      ],
    );
  }
}
