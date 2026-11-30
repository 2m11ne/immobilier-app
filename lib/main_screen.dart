import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'constants.dart';
import 'home_screen.dart';
import 'messages_screen.dart';
import 'calculator_screen.dart';
import 'settings_screen.dart';
import 'models.dart';
import 'widgets.dart';
import 'map_screen.dart';
import 'publish_screen.dart'; // Import for the Publish screen
import 'edit_profile_screen.dart'; // Import for the Edit Profile screen

class MainScreen extends StatefulWidget {
  final VoidCallback? onLoginRequested;
  const MainScreen({super.key, this.onLoginRequested});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int index = 0;

  final icons = const [
    Icons.apartment,        
    Icons.favorite_outline, 
    Icons.add_circle_outline, // Publish button in the middle
    Icons.map_outlined,
    Icons.chat_bubble_outline, 
    Icons.settings_outlined,   
  ];

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(
        onLoginRequested: widget.onLoginRequested,
        onProfileTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const EditProfileScreen())),
      ),
      const MyFavoritesScreen(),
      const SizedBox(), // Placeholder for Publish
      const MapScreen(),
      const MessagesScreen(),
      const SettingsScreen(),
    ];

    return Scaffold(
      extendBody: true,
      body: IndexedStack(index: index, children: pages),
      bottomNavigationBar: DarekGlassNavBar(
        currentIndex: index,
        icons: icons,
        onTap: (i) {
          // Handle Publish (Middle button)
          if (i == 2) {
            if (widget.onLoginRequested != null) {
              showMsg(context, 'Please create an account to publish!');
            } else {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const PublishScreen()));
            }
            return;
          }

          final isLocked = (i == 1 || i == 4 || i == 5);
          if (widget.onLoginRequested != null && isLocked) {
            showMsg(context, 'Please create an account to access this feature!');
          } else {
            setState(() => index = i);
          }
        },
      ),
    );
  }
}

class MyFavoritesScreen extends StatefulWidget {
  const MyFavoritesScreen({super.key});

  @override
  State<MyFavoritesScreen> createState() => _MyFavoritesScreenState();
}

class _MyFavoritesScreenState extends State<MyFavoritesScreen> {
  @override
  Widget build(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser;
    
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const PageHeader(title: 'My Favorites', showBack: false),
              const SizedBox(height: 20),
              Expanded(
                child: user == null 
                  ? const EmptyState(
                      icon: Icons.lock_outline,
                      title: 'Login required',
                      subtitle: 'Please log in to see your favorite properties.',
                    )
                  : RefreshIndicator(
                      color: kTeal,
                      onRefresh: () async {
                        await Future.delayed(const Duration(seconds: 1));
                        setState(() {}); // FIXED: This triggers the FutureBuilder to reload
                      },
                      child: FutureBuilder<List<dynamic>>(
                        future: Supabase.instance.client
                            .from('favorites')
                            .select('properties(*)')
                            .eq('user_id', user.id)
                            .order('created_at', ascending: false),
                        builder: (context, snapshot) {
                          if (snapshot.hasError) {
                            return const EmptyState(
                              icon: Icons.error_outline,
                              title: 'Something went wrong',
                              subtitle: 'Could not load favorites.',
                            );
                          }
                          if (snapshot.connectionState == ConnectionState.waiting) {
                            return const LoadingView();
                          }
                          
                          final favs = snapshot.data ?? [];
                          if (favs.isEmpty) {
                            return const EmptyState(
                              icon: Icons.favorite_border,
                              title: 'No favorites yet',
                              subtitle: 'Tap the heart on a property to save it here.',
                            );
                          }
                          
                          final properties = favs
                              .map((f) => Property.fromMap(f['properties']))
                              .toList();

                          return ListView.builder(
                            itemCount: properties.length,
                            itemBuilder: (_, i) => PropertyCard(property: properties[i]),
                          );
                        },
                      ),
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}