import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'chat_screen.dart';
import 'constants.dart';
import 'models.dart';
import 'widgets.dart';

class DetailsScreen extends StatelessWidget {
  final Property property;
  const DetailsScreen({super.key, required this.property});

  bool get _isOwner => Supabase.instance.client.auth.currentUser?.id == property.ownerId;

  Future<void> _rent(BuildContext context) async {
    if (Supabase.instance.client.auth.currentUser == null) {
      showMsg(context, 'Please create an account to rent this property!');
      return;
    }
    final ok = await confirmDialog(context, 'Rent this property', 'Send a rent request?');
    if (!ok || !context.mounted) return;
    try {
      await startChat(context, otherUid: property.ownerId, otherName: property.ownerName, firstMessage: 'Hello, I am interested in renting "${property.title}".');
    } catch (e) {
      if (context.mounted) showMsg(context, 'Error: $e');
    }
  }

  Future<void> _delete(BuildContext context) async {
    final ok = await confirmDialog(context, 'Delete property', 'This cannot be undone. Delete it?');
    if (!ok) return;
    try {
      final supabase = Supabase.instance.client;
      await supabase.from('properties').delete().eq('id', property.id);
      if (context.mounted) Navigator.pop(context);
    } catch (e) {
      if (context.mounted) showMsg(context, 'Error: $e');
    }
  }

  void _openFullMap(BuildContext context) {
    final lat = property.latitude;
    final lng = property.longitude;
    if (lat == null || lng == null) return;

    showModalBottomSheet(
      context: context, isScrollControlled: true, backgroundColor: Colors.transparent,
      builder: (ctx) => SizedBox(
        height: MediaQuery.of(ctx).size.height * 0.8,
        child: GlassCard(
          radius: 32, padding: EdgeInsets.zero,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Property Location', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: kNavy)),
                    IconButton(icon: const Icon(Icons.close, color: kNavy), onPressed: () => Navigator.pop(ctx)),
                  ],
                ),
              ),
              Expanded(
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(bottom: Radius.circular(32)),
                  child: FlutterMap(
                    options: MapOptions(initialCenter: LatLng(lat, lng), initialZoom: 15.0),
                    children: [
                      TileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png', userAgentPackageName: 'com.example.immobilier_app'),
                      MarkerLayer(markers: [Marker(point: LatLng(lat, lng), width: 50, height: 50, child: const Icon(Icons.location_on, color: kRed, size: 50))]),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMap(BuildContext context) {
    final lat = property.latitude;
    final lng = property.longitude;
    if (lat == null || lng == null) return const SizedBox.shrink();
    
    return GestureDetector(
      onTap: () => _openFullMap(context),
      child: Container(
        height: 160,
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), border: Border.all(color: kGlassBorder)),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            children: [
              FlutterMap(
                options: MapOptions(initialCenter: LatLng(lat, lng), initialZoom: 14.0, interactionOptions: const InteractionOptions(flags: InteractiveFlag.none)),
                children: [
                  TileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png', userAgentPackageName: 'com.example.immobilier_app'),
                  MarkerLayer(markers: [Marker(point: LatLng(lat, lng), width: 40, height: 40, child: const Icon(Icons.location_on, color: kTeal, size: 40))]),
                ],
              ),
              Positioned(
                bottom: 8, right: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  color: Colors.white.withValues(alpha: 0.8),
                  child: const Text('Tap to expand', style: TextStyle(fontSize: 10, color: kNavy)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = property;
    final allImages = p.images.isNotEmpty ? p.images : [p.imageUrl];

    return Scaffold(
      body: SafeArea(
        top: false,
        child: Stack(
          children: [
            // Swipe Images
            SizedBox(
              height: MediaQuery.of(context).size.height * 0.45,
              width: double.infinity,
              child: PageView.builder(
                itemCount: allImages.length,
                itemBuilder: (_, i) => NetImg(allImages[i]),
              ),
            ),
            Positioned(
              top: MediaQuery.of(context).padding.top + 10,
              left: 20,
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.3), shape: BoxShape.circle),
                  child: const Icon(Icons.arrow_back, color: Colors.white),
                ),
              ),
            ),
            DraggableScrollableSheet(
              initialChildSize: 0.6, minChildSize: 0.6, maxChildSize: 0.95,
              builder: (context, scrollController) {
                return GlassCard(
                  radius: 32, padding: EdgeInsets.zero,
                  child: ListView(
                    controller: scrollController,
                    padding: const EdgeInsets.all(24),
                    children: [
                      Text(p.title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: kNavy)),
                      const SizedBox(height: 8),
                      Text('${money(p.price)} TND', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: kTeal)),
                      const SizedBox(height: 8),
                      Row(children: [const Icon(Icons.location_on, color: kGrey, size: 16), const SizedBox(width: 4), Text(p.location, style: const TextStyle(color: kGrey))]),
                      const SizedBox(height: 24),
                      Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
                        InfoChip(icon: Icons.bed_outlined, label: '${p.bedrooms} Beds'),
                        InfoChip(icon: Icons.square_foot, label: '${p.sqft} m²'),
                        InfoChip(icon: Icons.category_outlined, label: p.category),
                      ]),
                      const SizedBox(height: 24),
                      const Text('Description', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: kNavy)),
                      const SizedBox(height: 8),
                      Text(p.description, style: const TextStyle(color: kGrey, height: 1.5)),
                      const SizedBox(height: 24),
                      const Text('Location', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: kNavy)),
                      const SizedBox(height: 8),
                      _buildMap(context),
                      const SizedBox(height: 80),
                    ],
                  ),
                );
              },
            ),
            Positioned(
              bottom: 0, left: 0, right: 0,
              child: Container(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
                color: Colors.white,
                child: _isOwner 
                  ? ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: kRed, padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                      onPressed: () => _delete(context),
                      child: const Text('Delete Property', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                    )
                  : ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: kTeal, padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                      onPressed: () => _rent(context),
                      child: const Text('Message Owner', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}