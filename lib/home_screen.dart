import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'all_properties_screen.dart';
import 'constants.dart';
import 'models.dart';
import 'widgets.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback? onLoginRequested;
  final VoidCallback? onProfileTap;
  const HomeScreen({super.key, this.onLoginRequested, this.onProfileTap});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int? category;
  String query = '';
  double? maxPrice;
  final priceCtrl = TextEditingController();
  final searchCtrl = TextEditingController();
  bool isBuying = true;

  final icons = const [Icons.apartment, Icons.home_outlined, Icons.business, Icons.villa];

  List<Property> _filter(List<Property> all) {
    final q = query.trim().toLowerCase();
    return all.where((p) {
      if (category != null && p.category != kCategories[category!]) return false;
      if (maxPrice != null && p.price > maxPrice!) return false;
      if (q.isNotEmpty &&
          !(p.title.toLowerCase().contains(q) ||
              p.location.toLowerCase().contains(q))) return false;
      return true;
    }).toList();
  }

  void _openFilter() {
    priceCtrl.text = maxPrice == null ? '' : money(maxPrice!);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(24, 24, 24, 24 + MediaQuery.of(ctx).viewInsets.bottom),
        child: GlassCard(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Filter', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: kNavy)),
              const SizedBox(height: 18),
              const Text('Maximum price (TND)', style: TextStyle(color: kGrey)),
              const SizedBox(height: 8),
              AppTextField(
                controller: priceCtrl,
                hint: 'e.g. 1500',
                icon: Icons.attach_money,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
              ),
              const SizedBox(height: 18),
              Row(children: [
                Expanded(
                  child: TextButton(
                    onPressed: () {
                      setState(() => maxPrice = null);
                      Navigator.pop(ctx);
                    },
                    child: const Text('Clear', style: TextStyle(color: kGrey)),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: PrimaryButton(
                    label: 'Apply',
                    onTap: () {
                      setState(() => maxPrice = double.tryParse(priceCtrl.text.trim()));
                      Navigator.pop(ctx);
                    },
                  ),
                ),
              ]),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        top: false,
        child: RefreshIndicator(
          color: kTeal,
          onRefresh: () async {
            await Future.delayed(const Duration(seconds: 1));
            setState(() {});
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeroHeader(),
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSegmentedToggle(),
                      const SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(AppLanguage.get('categories'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: kNavy)),
                          GestureDetector(
                            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AllPropertiesScreen(title: 'All Properties'))),
                            child: Text(AppLanguage.get('see_all'), style: const TextStyle(color: kTeal, fontSize: 14, fontWeight: FontWeight.w600)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      _buildCategories(),
                      const SizedBox(height: 28),
                      _buildFeatured(),
                    ],
                  ),
                ),
                const SizedBox(height: 100),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeroHeader() {
    return Stack(
      children: [
        Container(
          height: 335,
          width: double.infinity,
          color: kTeal,
          child: Image.network(
            'https://images.unsplash.com/photo-1600596542815-ffad4c1539a9?ixlib=rb-4.0.3&auto=format&fit=crop&w=1000&q=80',
            fit: BoxFit.cover,
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) return child;
              return Container(color: kTealLight);
            },
            errorBuilder: (context, error, stackTrace) {
              return Container(color: kTeal);
            },
          ),
        ),
        Container(
          height: 335,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withValues(alpha: 0.6),
                Colors.transparent,
                Colors.black.withValues(alpha: 0.7),
              ],
            ),
          ),
        ),
        Positioned.fill(
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          ClipOval(
                            child: Image.asset(
                              'assets/images/icon.png',
                              width: 32,
                              height: 32,
                              fit: BoxFit.cover,
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Text('Darek', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
                        ],
                      ),
                      StreamBuilder<AuthState>(
                        stream: Supabase.instance.client.auth.onAuthStateChange,
                        builder: (context, snap) {
                          final user = Supabase.instance.client.auth.currentUser;
                          final isGuest = user == null;
                          return GestureDetector(
                            onTap: () {
                              if (isGuest) {
                                widget.onLoginRequested?.call();
                              } else {
                                widget.onProfileTap?.call();
                              }
                            },
                            child: CircleAvatar(
                              radius: 20,
                              backgroundColor: Colors.white.withValues(alpha: 0.2),
                              backgroundImage: user?.userMetadata?['avatar_url'] != null 
                                  ? NetworkImage(user!.userMetadata!['avatar_url']) 
                                  : null,
                              child: user?.userMetadata?['avatar_url'] == null 
                                  ? const Icon(Icons.person, color: Colors.white) 
                                  : null,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  const Spacer(),
                  Text(AppLanguage.get('find_home'), style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w800, height: 1.1)),
                  const SizedBox(height: 8),
                  Text(AppLanguage.get('discover'), style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 13)),
                  const SizedBox(height: 20),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                      child: Container(
                        height: 54,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.search, color: Colors.white),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextField(
                                controller: searchCtrl,
                                onChanged: (v) => setState(() => query = v),
                                style: const TextStyle(color: Colors.white),
                                decoration: InputDecoration(
                                  hintText: AppLanguage.get('search_hint'),
                                  hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.7)),
                                  border: InputBorder.none,
                                ),
                              ),
                            ),
                            GestureDetector(
                              onTap: _openFilter,
                              child: const Icon(Icons.tune, color: Colors.white),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSegmentedToggle() {
    return Container(
      height: 50,
      decoration: BoxDecoration(
        color: kGlassWhite,
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: kGlassBorder),
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() => isBuying = true),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  gradient: isBuying ? const LinearGradient(colors: [kTealGradientStart, kTealGradientEnd]) : null,
                  borderRadius: BorderRadius.circular(22),
                ),
                alignment: Alignment.center,
                child: Text('Buy', style: TextStyle(color: isBuying ? Colors.white : kGrey, fontWeight: FontWeight.w700)),
              ),
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() => isBuying = false),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  gradient: !isBuying ? const LinearGradient(colors: [kTealGradientStart, kTealGradientEnd]) : null,
                  borderRadius: BorderRadius.circular(22),
                ),
                alignment: Alignment.center,
                child: Text('Rent', style: TextStyle(color: !isBuying ? Colors.white : kGrey, fontWeight: FontWeight.w700)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategories() {
    return SizedBox(
      height: 90,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: kCategories.length,
        itemBuilder: (context, i) {
          final selected = i == category;
          return GestureDetector(
            onTap: () => setState(() => category = selected ? null : i),
            child: Container(
              width: 80,
              margin: const EdgeInsets.only(right: 12),
              decoration: BoxDecoration(
                color: selected ? kTeal : kGlassWhite,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: selected ? kTeal : kGlassBorder),
                boxShadow: selected ? [BoxShadow(color: kTeal.withAlpha(50), blurRadius: 10, offset: const Offset(0, 4))] : [],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icons[i], color: selected ? Colors.white : kTeal, size: 28),
                  const SizedBox(height: 8),
                  Text(kCategories[i], style: TextStyle(color: selected ? Colors.white : kNavy, fontSize: 12, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildFeatured() {
    return FutureBuilder<List<dynamic>>(
      future: Supabase.instance.client.from('properties').select().order('created_at', ascending: false),
      builder: (context, snapshot) {
        if (snapshot.hasError) return const EmptyState(icon: Icons.error_outline, title: 'Error', subtitle: 'Could not load properties.');
        if (snapshot.connectionState == ConnectionState.waiting) return const LoadingView();

        final all = (snapshot.data ?? []).map((data) => Property.fromMap(data)).toList();
        final list = _filter(all);

        if (all.isEmpty) return const EmptyState(icon: Icons.home_work_outlined, title: 'No properties yet', subtitle: 'Be the first to publish!');
        if (list.isEmpty) return const EmptyState(icon: Icons.search_off, title: 'No property found', subtitle: 'Try another search.');

        return Column(
          children: list.map((p) => PropertyCard(property: p)).toList(),
        );
      },
    );
  }
}