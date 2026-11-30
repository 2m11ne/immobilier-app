import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geocoding/geocoding.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'constants.dart';
import 'widgets.dart';

class PublishScreen extends StatefulWidget {
  const PublishScreen({super.key});

  @override
  State<PublishScreen> createState() => _PublishScreenState();
}

class _PublishScreenState extends State<PublishScreen> {
  final _formKey = GlobalKey<FormState>();
  final titleCtrl = TextEditingController();
  final priceCtrl = TextEditingController();
  final locationCtrl = TextEditingController();
  final descCtrl = TextEditingController();
  final bedsCtrl = TextEditingController();
  final sqftCtrl = TextEditingController();
  final picker = ImagePicker();

  String category = kCategories[0];
  final List<File> images = [];
  bool loading = false;
  double? lat;
  double? lng;
  bool isCheckingAddress = false;

  @override
  void dispose() {
    titleCtrl.dispose();
    priceCtrl.dispose();
    locationCtrl.dispose();
    descCtrl.dispose();
    bedsCtrl.dispose();
    sqftCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImages() async {
    if (images.length >= 5) {
      showMsg(context, 'Maximum 5 images allowed.');
      return;
    }
    final picked = await picker.pickMultiImage(imageQuality: 70);
    if (picked.isNotEmpty) {
      setState(() {
        for (var p in picked) {
          if (images.length < 5) images.add(File(p.path));
        }
      });
    }
  }

  Future<void> _checkAddress(String address) async {
    if (address.trim().length < 3) return;
    setState(() => isCheckingAddress = true);
    try {
      final results = await locationFromAddress(address.trim());
      if (results.isNotEmpty) {
        setState(() {
          lat = results.first.latitude;
          lng = results.first.longitude;
        });
      }
    } catch (e) {
      setState(() {
        lat = null;
        lng = null;
      });
    } finally {
      setState(() => isCheckingAddress = false);
    }
  }

  Future<void> _publish() async {
    if (!_formKey.currentState!.validate()) return;
    if (images.isEmpty) {
      showMsg(context, 'Please select at least 1 photo.');
      return;
    }
    if (lat == null || lng == null) {
      showMsg(context, 'Please verify a valid real-world address.');
      return;
    }

    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;

    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() => loading = true);

    try {
      final supabase = Supabase.instance.client;
      final List<String> imageUrls = [];

      for (int i = 0; i < images.length; i++) {
        final fileName = '${user.id}/${DateTime.now().millisecondsSinceEpoch}_$i.jpg';
        await supabase.storage.from('properties').upload(fileName, images[i]);
        imageUrls.add(supabase.storage.from('properties').getPublicUrl(fileName));
      }

      final profile = await supabase.from('profiles').select('name').eq('id', user.id).maybeSingle();
      final ownerName = profile?['name'] ?? user.email ?? 'User';

      await supabase.from('properties').insert({
        'title': titleCtrl.text.trim(),
        'description': descCtrl.text.trim(),
        'location': locationCtrl.text.trim(),
        'image_url': imageUrls.first,
        'images': imageUrls,
        'category': category,
        'owner_id': user.id,
        'owner_name': ownerName,
        'price': double.parse(priceCtrl.text.trim()),
        'bedrooms': int.tryParse(bedsCtrl.text.trim()) ?? 0,
        'sqft': int.tryParse(sqftCtrl.text.trim()) ?? 0,
        'latitude': lat,
        'longitude': lng,
      });

      navigator.pop();
      messenger.showSnackBar(const SnackBar(
        content: Text('Property published!'),
        backgroundColor: kNavy,
        behavior: SnackBarBehavior.floating,
      ));
    } catch (e) {
      if (mounted) showMsg(context, 'Could not publish: $e');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  String? _required(String? v) => (v == null || v.trim().isEmpty) ? 'Required' : null;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const PageHeader(title: 'Publish Property'),
              const SizedBox(height: 20),
              Expanded(
                child: SingleChildScrollView(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        GestureDetector(
                          onTap: _pickImages,
                          child: Container(
                            height: 100,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: kGlassWhite,
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(color: kTeal, width: 1.5),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.add_photo_alternate_outlined, size: 36, color: kTeal),
                                const SizedBox(height: 4),
                                Text('Upload Photos (${images.length}/5)', style: const TextStyle(color: kNavy, fontWeight: FontWeight.w600)),
                              ],
                            ),
                          ),
                        ),
                        if (images.isNotEmpty)
                          SizedBox(
                            height: 80,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              itemCount: images.length,
                              itemBuilder: (_, i) => Stack(
                                children: [
                                  Container(
                                    margin: const EdgeInsets.only(right: 8, top: 8),
                                    width: 70, height: 70,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(12),
                                      image: DecorationImage(image: FileImage(images[i]), fit: BoxFit.cover),
                                    ),
                                  ),
                                  Positioned(
                                    top: 4, right: 4,
                                    child: GestureDetector(
                                      onTap: () => setState(() => images.removeAt(i)),
                                      child: Container(
                                        padding: const EdgeInsets.all(2),
                                        decoration: const BoxDecoration(color: kRed, shape: BoxShape.circle),
                                        child: const Icon(Icons.close, color: Colors.white, size: 14),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        const SizedBox(height: 20),
                        
                        AppTextField(controller: titleCtrl, hint: 'Property Title', icon: Icons.title, validator: _required),
                        const SizedBox(height: 14),
                        Row(
                          children: List.generate(kCategories.length, (i) {
                            final selected = category == kCategories[i];
                            return Expanded(
                              child: GestureDetector(
                                onTap: () => setState(() => category = kCategories[i]),
                                child: Container(
                                  height: 46,
                                  margin: EdgeInsets.only(right: i == kCategories.length - 1 ? 0 : 8),
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: selected ? kTeal : kGlassWhite,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(kCategories[i], style: TextStyle(fontWeight: FontWeight.w600, color: selected ? Colors.white : kNavy, fontSize: 13)),
                                ),
                              ),
                            );
                          }),
                        ),
                        const SizedBox(height: 14),
                        AppTextField(controller: priceCtrl, hint: 'Price (TND)', icon: Icons.attach_money, keyboardType: const TextInputType.numberWithOptions(decimal: true), validator: (v) => double.tryParse(v ?? '') == null ? 'Invalid' : null),
                        const SizedBox(height: 14),
                        Row(children: [
                          Expanded(child: AppTextField(controller: bedsCtrl, hint: 'Beds', icon: Icons.bed_outlined, keyboardType: TextInputType.number)),
                          const SizedBox(width: 10),
                          Expanded(child: AppTextField(controller: sqftCtrl, hint: 'm²', icon: Icons.square_foot, keyboardType: TextInputType.number)),
                        ]),
                        const SizedBox(height: 14),
                        AppTextField(controller: locationCtrl, hint: 'Location (e.g. Sfax)', icon: Icons.location_on_outlined, validator: _required),
                        
                        // MAP VERIFICATION BUTTON
                        TextButton(
                          onPressed: () => _checkAddress(locationCtrl.text),
                          child: const Text('Verify Map Location', style: TextStyle(color: kTeal)),
                        ),
                        
                        // MAP PREVIEW
                        if (lat != null && lng != null)
                          Container(
                            height: 150,
                            margin: const EdgeInsets.only(bottom: 14),
                            decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), border: Border.all(color: kTeal)),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: FlutterMap(
                                options: MapOptions(initialCenter: LatLng(lat!, lng!), initialZoom: 14.0, interactionOptions: const InteractionOptions(flags: InteractiveFlag.none)),
                                children: [
                                  TileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png', userAgentPackageName: 'com.example.immobilier_app'),
                                  MarkerLayer(markers: [Marker(point: LatLng(lat!, lng!), width: 40, height: 40, child: const Icon(Icons.location_on, color: kRed, size: 40))]),
                                ],
                              ),
                            ),
                          )
                        else if (locationCtrl.text.isNotEmpty)
                          const Padding(
                            padding: EdgeInsets.only(bottom: 14),
                            child: Text('Invalid address. Try a real city.', style: TextStyle(color: kRed, fontSize: 12)),
                          ),

                        const SizedBox(height: 14),
                        AppTextField(controller: descCtrl, hint: 'Description', maxLines: 3, validator: _required),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              PrimaryButton(label: 'Publish', loading: loading, onTap: _publish),
            ],
          ),
        ),
      ),
    );
  }
}