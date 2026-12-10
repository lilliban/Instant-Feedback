import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../api.dart';
import '../l10n/app_localizations.dart';
import '../theme.dart';
import 'common.dart';

/// Map with the companies that have coordinates. Places that would
/// overlap are shown as one dot with their number.
class MapView extends StatelessWidget {
  const MapView({
    super.key,
    required this.center,
    required this.companies,
    this.controller,
    this.me,
    this.onTap,
    this.onMapTap,
    this.zoom = 14,
    this.interactive = true,
  });

  final LatLng center;
  final List<Company> companies;
  final MapController? controller;
  final LatLng? me;
  final ValueChanged<Company>? onTap;
  final VoidCallback? onMapTap;
  final double zoom;
  final bool interactive;

  @override
  Widget build(BuildContext context) => FlutterMap(
    mapController: controller,
    options: MapOptions(
      initialCenter: center,
      initialZoom: zoom,
      onTap: onMapTap == null ? null : (_, _) => onMapTap!(),
      interactionOptions: InteractionOptions(
        flags: interactive
            ? InteractiveFlag.all & ~InteractiveFlag.rotate
            : InteractiveFlag.none,
      ),
    ),
    children: [
      TileLayer(
        urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
        // Required by the OpenStreetMap tile usage policy.
        userAgentPackageName: 'ch.instantfeedback.instant_feedback',
      ),
      _Places(companies: companies, onTap: onTap),
      if (me != null)
        MarkerLayer(
          markers: [
            // "You are here": the star mascot with a soft halo.
            Marker(
              point: me!,
              width: 72,
              height: 72,
              child: Semantics(
                label: AppLocalizations.of(context).mapYou,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: Color(0x330A6648),
                    shape: BoxShape.circle,
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(color: Brand.green, width: 3),
                      boxShadow: Brand.cardShadow,
                    ),
                    padding: const EdgeInsets.all(5),
                    child: Image.asset(
                      'assets/mascot/great.png',
                      excludeFromSemantics: true,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      // The attribution of the data and of the style must stay visible.
      Align(
        alignment: interactive ? Alignment.centerRight : Alignment.bottomRight,
        child: Container(
          color: Colors.white70,
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            '© OpenStreetMap contributors',
            style: text(9, FontWeight.w500, Brand.secondary),
          ),
        ),
      ),
    ],
  );
}

class _Places extends StatelessWidget {
  const _Places({required this.companies, this.onTap});

  final List<Company> companies;
  final ValueChanged<Company>? onTap;

  /// Distance on screen below which two places are grouped.
  static const _radius = 46.0;

  @override
  Widget build(BuildContext context) {
    final camera = MapCamera.of(context);
    final groups = <(Offset, List<Company>)>[];
    for (final c in companies) {
      if (c.latitude == null || c.longitude == null) continue;
      final pixel = camera.projectAtZoom(LatLng(c.latitude!, c.longitude!));
      final near = groups.where((g) => (g.$1 - pixel).distance < _radius);
      if (near.isEmpty) {
        groups.add((pixel, [c]));
      } else {
        near.first.$2.add(c);
      }
    }
    return MarkerLayer(
      markers: [
        for (final (_, group) in groups)
          Marker(
            point: LatLng(group.first.latitude!, group.first.longitude!),
            width: 48,
            height: 48,
            child: group.length == 1
                ? Tooltip(
                    message: group.first.name,
                    child: GestureDetector(
                      onTap: onTap == null ? null : () => onTap!(group.first),
                      child: CategoryBadge(group.first.category, marker: true),
                    ),
                  )
                : GestureDetector(
                    // Zooming in separates the places of the group.
                    onTap: () => MapController.of(context).move(
                      LatLng(group.first.latitude!, group.first.longitude!),
                      camera.zoom + 2,
                    ),
                    child: Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Brand.green,
                        shape: BoxShape.circle,
                        border: Border.all(color: Brand.lime, width: 3),
                      ),
                      child: Text(
                        '${group.length}',
                        style: text(16, FontWeight.w800, Colors.white),
                      ),
                    ),
                  ),
          ),
      ],
    );
  }
}
