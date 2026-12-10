import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../api.dart';
import '../l10n/app_localizations.dart';
import '../theme.dart';
import 'common.dart';
import 'map_view.dart';
import 'place_card.dart';

/// Start screen: map of the places, with a sheet to rate one directly.
class MapScreen extends StatefulWidget {
  const MapScreen({
    super.key,
    required this.api,
    required this.onSearch,
    required this.onScan,
    required this.onOpen,
    required this.onRate,
  });

  final ApiClient api;
  final VoidCallback onSearch;
  final VoidCallback onScan;
  final ValueChanged<Company> onOpen;
  final void Function(Company company, int stars) onRate;

  @override
  State<MapScreen> createState() => MapScreenState();
}

class MapScreenState extends State<MapScreen> {
  static const _olten = LatLng(47.3515, 7.9040);

  /// Height of the collapsed sheet, which only shows the number of places.
  static const _peek = 92.0;

  final _map = MapController();
  final _sheetController = DraggableScrollableController();
  ScrollController? _scroll;

  /// Current size of the sheet, as a fraction of the screen.
  final _extent = ValueNotifier<double>(0);
  String? _category;
  LatLng? _me;
  late Future<List<Option>> _categories = widget.api.categories();

  String? _language;

  /// The categories come from the server in the language of the app, so they
  /// are loaded again when the language changes.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final language = Localizations.localeOf(context).languageCode;
    if (_language != null && _language != language) {
      _categories = widget.api.categories();
    }
    _language = language;
  }

  late Future<(List<Company>, Map<String, Rating>)> _places = _fetch();

  Future<(List<Company>, Map<String, Rating>)> _fetch() async {
    final companies = await widget.api.search(
      '',
      _category,
      lat: _me?.latitude,
      lon: _me?.longitude,
    );
    return (companies, await widget.api.ratings());
  }

  void reload() => setState(() {
    _places = _fetch();
    _categories = widget.api.categories();
  });

  /// Asks for the permission only when the user taps the button.
  Future<void> _locate() async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        throw const PermissionDeniedException(null);
      }
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          timeLimit: Duration(seconds: 10),
        ),
      );
      if (!mounted) return;
      _me = LatLng(position.latitude, position.longitude);
      _map.move(_me!, 15);
      reload();
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l.locationDenied)));
    }
  }

  @override
  void dispose() {
    _map.dispose();
    _sheetController.dispose();
    _extent.dispose();
    super.dispose();
  }

  void _expand(double size) {
    if (!_sheetController.isAttached) return;
    // The list must be at the top, otherwise the sheet cannot be dragged down.
    if (_scroll?.hasClients ?? false) _scroll!.jumpTo(0);
    _sheetController.animateTo(
      size,
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: FutureBuilder<(List<Company>, Map<String, Rating>)>(
        future: _places,
        builder: (context, snapshot) => LayoutBuilder(
          builder: (context, box) {
            final height = box.maxHeight;
            final headerHeight = MediaQuery.paddingOf(context).top + 124;
            final min = _peek / height;
            // Fully open, the sheet is a list page below the search field.
            final max = 1 - headerHeight / height;
            final companies = snapshot.data?.$1 ?? const <Company>[];
            final ratings = snapshot.data?.$2 ?? const <String, Rating>{};
            bool isFull(double extent) => extent > max - 0.02;
            return Stack(
              children: [
                Positioned.fill(
                  child: MapView(
                    controller: _map,
                    center: _olten,
                    companies: companies,
                    me: _me,
                    onTap: widget.onOpen,
                    onMapTap: () => _expand(min),
                  ),
                ),
                NotificationListener<DraggableScrollableNotification>(
                  onNotification: (n) {
                    _extent.value = n.extent;
                    return false;
                  },
                  child: _sheet(snapshot, companies, ratings, min, max),
                ),
                ValueListenableBuilder<double>(
                  valueListenable: _extent,
                  builder: (context, extent, _) => Positioned(
                    left: 0,
                    right: 0,
                    top: 0,
                    height: headerHeight,
                    child: _header(context, isFull(extent)),
                  ),
                ),
                ValueListenableBuilder<double>(
                  valueListenable: _extent,
                  builder: (context, extent, _) {
                    final current = extent == 0 ? min : extent;
                    if (current > 0.65) {
                      return Positioned(
                        left: 0,
                        right: 0,
                        bottom: 40,
                        child: Center(
                          child: FloatingActionButton.extended(
                            heroTag: 'map',
                            backgroundColor: Brand.green,
                            foregroundColor: Colors.white,
                            shape: const StadiumBorder(),
                            onPressed: () => _expand(min),
                            icon: const Icon(Icons.map_outlined),
                            label: Text(
                              AppLocalizations.of(context).map,
                              style: text(14, FontWeight.w800, Colors.white),
                            ),
                          ),
                        ),
                      );
                    }
                    return Positioned(
                      right: 16,
                      bottom: current * height + 36,
                      child: FloatingActionButton.small(
                        heroTag: 'locate',
                        tooltip: AppLocalizations.of(context).allowLocation,
                        shape: const CircleBorder(),
                        backgroundColor: Colors.white,
                        foregroundColor: Brand.green,
                        onPressed: _locate,
                        child: const Icon(Icons.near_me_outlined),
                      ),
                    );
                  },
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _searchBar(AppLocalizations l) => Material(
    color: Colors.white,
    elevation: 3,
    shadowColor: Colors.black26,
    shape: const StadiumBorder(side: BorderSide(color: Brand.track)),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: widget.onSearch,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        child: Row(
          children: [
            icon('search', size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                l.searchHint,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text(14, FontWeight.w500, Brand.muted),
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _header(BuildContext context, bool solid) {
    final l = AppLocalizations.of(context);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      color: solid ? Brand.background : Brand.background.withValues(alpha: 0),
      padding: EdgeInsets.fromLTRB(
        16,
        MediaQuery.paddingOf(context).top + 10,
        16,
        0,
      ),
      child: Column(
        children: [
          _searchBar(l),
          const SizedBox(height: 8),
          FutureBuilder<List<Option>>(
            future: _categories,
            builder: (context, snapshot) => SizedBox(
              height: 48,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  _chip(null, l.all),
                  for (final c in snapshot.data ?? const <Option>[])
                    _chip(c.id, c.label),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(String? id, String label) {
    final selected = _category == id;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        showCheckmark: false,
        shape: const StadiumBorder(),
        side: const BorderSide(color: Brand.track),
        color: WidgetStatePropertyAll(selected ? Brand.lime : Colors.white),
        labelStyle: text(13, FontWeight.w700, Brand.green),
        onSelected: (_) {
          _category = id;
          reload();
        },
      ),
    );
  }

  Widget _sheet(
    AsyncSnapshot<Object?> snapshot,
    List<Company> companies,
    Map<String, Rating> ratings,
    double min,
    double max,
  ) {
    final l = AppLocalizations.of(context);
    final loading = snapshot.connectionState != ConnectionState.done;
    return DraggableScrollableSheet(
      controller: _sheetController,
      initialChildSize: min,
      minChildSize: min,
      maxChildSize: max,
      snap: true,
      snapSizes: const [0.5],
      builder: (context, scroll) {
        _scroll = scroll;
        return ValueListenableBuilder<double>(
          valueListenable: _extent,
          // Square corners once the sheet is a full page.
          builder: (context, extent, list) => Container(
            // Keeps scrolled cards inside the rounded corners.
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: Brand.background,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(extent > max - 0.02 ? 0 : 24),
              ),
              boxShadow: const [
                BoxShadow(color: Color(0x260F1721), blurRadius: 20),
              ],
            ),
            child: list,
          ),
          child: ListView(
            controller: scroll,
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 96),
            children: [
              Center(
                child: Container(width: 44, height: 4, color: Brand.track),
              ),
              const SizedBox(height: 16),
              Text(
                loading || snapshot.hasError
                    ? l.nearby
                    : l.places(companies.length),
                textAlign: TextAlign.center,
                style: text(18, FontWeight.w800),
              ),
              const SizedBox(height: 20),
              if (loading)
                const Center(child: CircularProgressIndicator())
              else if (snapshot.hasError) ...[
                Text(l.loadError, textAlign: TextAlign.center),
                TextButton(onPressed: reload, child: Text(l.retry)),
              ] else ...[
                _scanCard(l),
                const SizedBox(height: 14),
                if (companies.isEmpty)
                  Text(l.noPlacesYet, textAlign: TextAlign.center),
                for (final c in companies) ...[
                  PlaceCard(
                    company: c,
                    rating: ratings[c.id],
                    meters: _meters(c),
                    onOpen: () => widget.onOpen(c),
                    onRate: (stars) => widget.onRate(c, stars),
                  ),
                  const SizedBox(height: 14),
                ],
              ],
            ],
          ),
        );
      },
    );
  }

  double? _meters(Company c) =>
      _me == null || c.latitude == null || c.longitude == null
      ? null
      : const Distance().as(
          LengthUnit.Meter,
          _me!,
          LatLng(c.latitude!, c.longitude!),
        );

  Widget _scanCard(AppLocalizations l) => Material(
    color: Brand.lime,
    borderRadius: BorderRadius.circular(22),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: widget.onScan,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const CircleAvatar(
              radius: 24,
              backgroundColor: Brand.green,
              child: Icon(Icons.nfc, color: Brand.lime),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l.scanTag,
                    style: text(16, FontWeight.w700, Brand.green),
                  ),
                  Text(
                    l.scanCardHint,
                    style: text(12, FontWeight.w500, Brand.green),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Brand.green),
          ],
        ),
      ),
    ),
  );
}
