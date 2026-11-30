import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'constants.dart';
import 'widgets.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final nameCtrl = TextEditingController();
  final bioCtrl = TextEditingController();
  final cardCtrl = TextEditingController();
  String? avatarUrl;
  bool loading = false;
  bool uploading = false;
  bool isVerified = false;

  @override
  void initState() {
    super.initState();
    final user = Supabase.instance.client.auth.currentUser;
    if (user != null) {
      nameCtrl.text = user.userMetadata?['name'] ?? '';
      bioCtrl.text = user.userMetadata?['bio'] ?? '';
      cardCtrl.text = user.userMetadata?['payment_method'] ?? '';
      avatarUrl = user.userMetadata?['avatar_url'];
      isVerified = user.userMetadata?['is_verified'] ?? false;
    }
  }

  Future<void> _uploadPhoto() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
    if (picked == null) return;

    setState(() => uploading = true);
    try {
      final user = Supabase.instance.client.auth.currentUser!;
      final file = File(picked.path);
      final fileName = '${user.id}/avatar_${DateTime.now().millisecondsSinceEpoch}.jpg';
      
      await Supabase.instance.client.storage.from('properties').upload(fileName, file);
      final url = Supabase.instance.client.storage.from('properties').getPublicUrl(fileName);
      
      await Supabase.instance.client.auth.updateUser(UserAttributes(data: {'avatar_url': url}));
      await Supabase.instance.client.from('profiles').update({'avatar_url': url}).eq('id', user.id);
      
      setState(() => avatarUrl = url);
      if (mounted) showMsg(context, 'Photo updated!');
    } catch (e) {
      if (mounted) showMsg(context, 'Error: $e');
    } finally {
      setState(() => uploading = false);
    }
  }

  Future<void> _save() async {
    setState(() => loading = true);
    try {
      final user = Supabase.instance.client.auth.currentUser!;
      final data = {
        'name': nameCtrl.text.trim(),
        'bio': bioCtrl.text.trim(),
        'payment_method': cardCtrl.text.trim(),
        'is_verified': isVerified,
      };
      await Supabase.instance.client.auth.updateUser(UserAttributes(data: data));
      await Supabase.instance.client.from('profiles').update(data).eq('id', user.id);
      
      if (mounted) {
        showMsg(context, 'Profile saved!');
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) showMsg(context, 'Error: $e');
    } finally {
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const PageHeader(title: 'Edit Profile'),
              const SizedBox(height: 20),
              GestureDetector(
                onTap: _uploadPhoto,
                child: Center(
                  child: Stack(
                    children: [
                      Avatar(url: avatarUrl, name: nameCtrl.text, radius: 50),
                      Positioned(
                        bottom: 0, right: 0,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: const BoxDecoration(color: kTeal, shape: BoxShape.circle),
                          child: uploading ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) : const Icon(Icons.camera_alt, color: Colors.white, size: 16),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              
              // Verified Account
              GlassCard(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(isVerified ? Icons.verified : Icons.verified_outlined, color: isVerified ? kTeal : kGrey, size: 30),
                    const SizedBox(width: 12),
                    const Expanded(child: Text('Verified Account (Pro)', style: TextStyle(fontWeight: FontWeight.w700, color: kNavy))),
                    Switch(value: isVerified, activeColor: kTeal, onChanged: (v) {
                      setState(() => isVerified = v);
                    }),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              AppTextField(controller: nameCtrl, hint: 'Full Name', icon: Icons.person_outline),
              const SizedBox(height: 12),
              AppTextField(controller: bioCtrl, hint: 'Bio', icon: Icons.info_outline, maxLines: 3),
              const SizedBox(height: 12),
              AppTextField(controller: cardCtrl, hint: 'Payment Method (Visa/Mastercard)', icon: Icons.credit_card),
              const SizedBox(height: 24),
              PrimaryButton(label: 'Save Changes', loading: loading, onTap: _save),
            ],
          ),
        ),
      ),
    );
  }
}