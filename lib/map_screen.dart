import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'constants.dart';
import 'models.dart';
import 'widgets.dart';
import 'details_screen.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  List<Marker> _markers = [];
  List<Property> _allProperties = [];
  List<Property> _filteredProperties = [];
  bool _isLoading = true;
  final MapController _mapController = MapController();
  static const LatLng _initialPosition = LatLng(36.8065, 10.1815);

  @override
  void initState() {
    super.initState();
    _loadProperties();
  }

  Future<void> _loadProperties() async {
    try {
      final data = await Supabase.instance.client.from('properties').select();
      final props = <Property>[];
      final markers = <Marker>[];

      for (var item in data) {
        final p = Property.fromMap(item);
        if (p.latitude != null && p.longitude != null) {
          props.add(p);
          markers.add(_createMarker(p));
        }
      }

      if (mounted) {
        setState(() {
          _allProperties = props;
          _filteredProperties = props;
          _markers = markers;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        showMsg(context, 'Error: $e');
      }
    }
  }

  Marker _createMarker(Property p) {
    return Marker(
      point: LatLng(p.latitude!, p.longitude!),
      width: 80, height: 60,
      child: GestureDetector(
        onTap: () => _showPropertyPreview(p),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(color: kTeal, borderRadius: BorderRadius.circular(12)),
              child: Text('${money(p.price)} TND', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700)),
            ),
            const Icon(Icons.location_on, color: kTeal, size: 32),
          ],
        ),
      ),
    );
  }

  void _onSearchChanged(String query) {
    setState(() {
      _filteredProperties = _allProperties.where((p) => 
        p.title.toLowerCase().contains(query.toLowerCase()) ||
        p.location.toLowerCase().contains(query.toLowerCase())
      ).toList();
      _markers = _filteredProperties.map(_createMarker).toList();
    });
  }

  void _showPropertyPreview(Property p) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: kGlassWhite, border: Border.all(color: kGlassBorder)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                GestureDetector(
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(context, MaterialPageRoute(builder: (_) => DetailsScreen(property: p)));
                  },
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: kGlassBorder)),
                    child: Row(children: [
                      SizedBox(height: 80, width: 80, child: ClipRRect(borderRadius: BorderRadius.circular(16), child: NetImg(p.imageUrl))),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('${money(p.price)} TND', style: const TextStyle(color: kTeal, fontWeight: FontWeight.w800, fontSize: 18)),
                          Text(p.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: kNavy, fontWeight: FontWeight.w600)),
                          Text(p.location, style: const TextStyle(color: kGrey, fontSize: 12), maxLines: 1),
                        ]),
                      ),
                    ]),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            if (_isLoading) const LoadingView() else FlutterMap(
              mapController: _mapController,
              options: const MapOptions(initialCenter: _initialPosition, initialZoom: 11.0),
              children: [
                TileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png', userAgentPackageName: 'com.example.immobilier_app'),
                MarkerLayer(markers: _markers),
              ],
            ),
            Positioned(
              top: MediaQuery.of(context).padding.top + 10,
              left: 20, right: 20,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                  child: Container(
                    height: 54,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(color: kGlassWhite, borderRadius: BorderRadius.circular(20), border: Border.all(color: kGlassBorder)),
                    child: Row(children: [
                      const Icon(Icons.search, color: kGrey),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          onChanged: _onSearchChanged,
                          style: const TextStyle(color: kNavy),
                          decoration: const InputDecoration(hintText: 'Search in map...', hintStyle: TextStyle(color: kGrey), border: InputBorder.none),
                        ),
                      ),
                    ]),
                  ),
                ),
              ),
            ),
            if (!_isLoading)
              DraggableScrollableSheet(
                initialChildSize: 0.25, minChildSize: 0.15, maxChildSize: 0.85,
                builder: (context, scrollController) {
                  return ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                      child: Container(
                        decoration: BoxDecoration(color: kGlassWhite, borderRadius: const BorderRadius.vertical(top: Radius.circular(32)), border: Border.all(color: kGlassBorder)),
                        child: Column(
                          children: [
                            Container(margin: const EdgeInsets.only(top: 12), width: 40, height: 4, decoration: BoxDecoration(color: kGrey.withValues(alpha: 0.3), borderRadius: BorderRadius.circular(2))),
                            Padding(
                              padding: const EdgeInsets.all(16),
                              child: Text('Nearby Properties (${_filteredProperties.length})', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: kNavy)),
                            ),
                            Expanded(
                              child: ListView.builder(
                                controller: scrollController,
                                padding: const EdgeInsets.symmetric(horizontal: 16),
                                itemCount: _filteredProperties.length,
                                itemBuilder: (_, i) => PropertyCard(property: _filteredProperties[i]),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}