import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'constants.dart';
import 'main.dart';
import 'widgets.dart';
import 'edit_profile_screen.dart'; // Correct import

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _isLoadingPrefs = true;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      AppLanguage.current = prefs.getString('language') ?? 'English';
      _isLoadingPrefs = false;
    });
  }

  Future<void> _saveLanguage(String lang) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language', lang);
    setState(() => AppLanguage.current = lang);
  }

  Future<void> _logout(BuildContext context) async {
    final ok = await confirmDialog(context, 'Log out', 'Are you sure?');
    if (!ok) return;
    await Supabase.instance.client.auth.signOut();
  }

  Future<void> _resetPassword(BuildContext context) async {
    final email = Supabase.instance.client.auth.currentUser?.email;
    if (email == null) return;
    
    showDialog(context: context, barrierDismissible: false, builder: (_) => const Center(child: CircularProgressIndicator(color: kTeal)));

    try {
      await Supabase.instance.client.auth.resetPasswordForEmail(email);
      if (context.mounted) {
        Navigator.pop(context);
        showMsg(context, 'Password reset link sent to $email');
      }
    } catch (e) {
      if (context.mounted) {
        Navigator.pop(context);
        showMsg(context, 'Error: $e');
      }
    }
  }

  void _showLanguagePicker(BuildContext context) {
    showModalBottomSheet(
      context: context, backgroundColor: Colors.transparent,
      builder: (ctx) => GlassCard(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(AppLanguage.get('language'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: kNavy)),
            const SizedBox(height: 16),
            _langTile(ctx, 'English', 'English'),
            _langTile(ctx, 'Français', 'French'),
            _langTile(ctx, 'العربية', 'Arabic'),
          ],
        ),
      ),
    );
  }

  Widget _langTile(BuildContext ctx, String title, String value) {
    return ListTile(
      title: Text(title, style: TextStyle(fontWeight: AppLanguage.current == value ? FontWeight.bold : FontWeight.normal)),
      trailing: AppLanguage.current == value ? const Icon(Icons.check, color: kTeal) : null,
      onTap: () {
        _saveLanguage(value);
        Navigator.pop(ctx);
        showMsg(context, 'Language changed to $title');
      },
    );
  }

  void _showAbout(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset('assets/images/icon.png', width: 60),
              const SizedBox(height: 16),
              const Text('Darek', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: kNavy)),
              const SizedBox(height: 8),
              const Text('Version 1.0.0', style: TextStyle(color: kGrey)),
              const SizedBox(height: 16),
              const Text('The best real estate app in Tunisia.', textAlign: TextAlign.center, style: TextStyle(color: kGrey)),
              const SizedBox(height: 24),
              PrimaryButton(label: 'Close', onTap: () => Navigator.pop(ctx)),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return const Scaffold(body: Center(child: Text('Please login')));
    if (_isLoadingPrefs) return const Scaffold(body: Center(child: CircularProgressIndicator(color: kTeal)));

    final name = user.userMetadata?['name'] ?? user.email?.split('@').first ?? 'User';

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              PageHeader(title: AppLanguage.get('settings'), showBack: false),
              const SizedBox(height: 24),

              GestureDetector(
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const EditProfileScreen())),
                child: GlassCard(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Avatar(url: user.userMetadata?['avatar_url'], name: name, radius: 30),
                      const SizedBox(width: 16),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: kNavy)), const SizedBox(height: 4), Text(AppLanguage.get('edit_profile'), style: const TextStyle(color: kTeal, fontSize: 13, fontWeight: FontWeight.w600))])),
                      const Icon(Icons.chevron_right, color: kGrey),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              _sectionHeader(AppLanguage.get('account')),
              GlassCard(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  children: [
                    _settingsTile(Icons.person_outline, AppLanguage.get('edit_profile'), () => Navigator.push(context, MaterialPageRoute(builder: (_) => const EditProfileScreen()))),
                    _divider(),
                    _settingsTile(Icons.lock_outline, AppLanguage.get('change_password'), () => _resetPassword(context)),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              _sectionHeader(AppLanguage.get('preferences')),
              GlassCard(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  children: [
                    ValueListenableBuilder<ThemeMode>(
                      valueListenable: themeNotifier,
                      builder: (context, mode, _) => _switchTile(Icons.dark_mode_outlined, AppLanguage.get('dark_mode'), mode == ThemeMode.dark, (v) => themeNotifier.value = v ? ThemeMode.dark : ThemeMode.light),
                    ),
                    _divider(),
                    _settingsTile(Icons.language, '${AppLanguage.get('language')} (${AppLanguage.current})', () => _showLanguagePicker(context)),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              _sectionHeader(AppLanguage.get('support')),
              GlassCard(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  children: [
                    _settingsTile(Icons.help_outline, AppLanguage.get('help'), () => showMsg(context, 'Contact us: support@darek.tn')),
                    _divider(),
                    _settingsTile(Icons.info_outline, AppLanguage.get('about'), () => _showAbout(context)),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              SizedBox(
                width: double.infinity, height: 54,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: kRedLight, foregroundColor: kRed, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                  onPressed: () => _logout(context),
                  child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [const Icon(Icons.logout, size: 20), const SizedBox(width: 8), Text(AppLanguage.get('logout'), style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16))]),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionHeader(String title) => Padding(padding: const EdgeInsets.only(left: 8, bottom: 8), child: Align(alignment: Alignment.centerLeft, child: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: kNavy))));

  Widget _settingsTile(IconData icon, String title, VoidCallback onTap) => ListTile(onTap: onTap, leading: Icon(icon, color: kTeal), title: Text(title, style: const TextStyle(color: kNavy, fontWeight: FontWeight.w500)), trailing: const Icon(Icons.chevron_right, color: kGrey, size: 20));

  Widget _switchTile(IconData icon, String title, bool value, ValueChanged<bool> onChanged) => ListTile(leading: Icon(icon, color: kTeal), title: Text(title, style: const TextStyle(color: kNavy, fontWeight: FontWeight.w500)), trailing: Switch(value: value, onChanged: onChanged, activeColor: kTeal));

  Widget _divider() => Divider(color: kGrey.withValues(alpha: 0.1), height: 1, indent: 56);
}