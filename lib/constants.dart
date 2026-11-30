import 'dart:ui';
import 'package:flutter/material.dart';

// --- COLORS ---
const kTeal = Color(0xFF1FA39A);
const kTealGradientStart = Color(0xFF2BB5AA);
const kTealGradientEnd = Color(0xFF168F89);
const kNavy = Color(0xFF0F2A2E);
const kGrey = Color(0xFF6B7C85);
const kBg = Color(0xFFEAF4F6);
const kRed = Color(0xFFE5484D);
const kRedLight = Color(0xFFFDECEC);
const kTealLight = Color(0xFFE3F5F3);

const kGlassWhite = Color(0xA6FFFFFF); 
const kGlassBorder = Color(0xB3FFFFFF); 
const kGlassShadow = Color(0x140F2A2E); 

const kCategories = ['Apartment', 'House', 'Office', 'Villa'];

// --- LANGUAGE SYSTEM ---
class AppLanguage {
  static String current = 'English';
  
  static String get(String key) {
    final en = {
      'home': 'Home',
      'search_hint': 'Search properties...',
      'find_home': 'Find your\ndream home',
      'discover': 'Discover the best properties in Tunisia',
      'categories': 'Categories',
      'see_all': 'See all',
      'featured': 'Featured Properties',
      'settings': 'Settings',
      'account': 'Account',
      'preferences': 'Preferences',
      'support': 'Support',
      'edit_profile': 'Edit Profile',
      'change_password': 'Change Password',
      'dark_mode': 'Dark Mode',
      'language': 'Language',
      'help': 'Help & Support',
      'about': 'About Darek',
      'logout': 'Logout',
      'save': 'Save Changes',
      'full_name': 'Full Name',
      'bio': 'Bio (Tell us about yourself)',
      'favorites': 'My Favorites',
      'messages': 'Messages',
      'map': 'Map',
      'calculator': 'Calculator',
      'no_props': 'No properties yet',
      'be_first': 'Be the first to publish!',
      'no_found': 'No property found',
      'try_search': 'Try another search.',
      'login_required': 'Login required',
      'please_login': 'Please log in to see your favorite properties.',
    };
    final fr = {
      'home': 'Accueil',
      'search_hint': 'Rechercher des propriétés...',
      'find_home': 'Trouvez votre\nmaison de rêve',
      'discover': 'Découvrez les meilleures propriétés en Tunisie',
      'categories': 'Catégories',
      'see_all': 'Voir tout',
      'featured': 'Propriétés en vedette',
      'settings': 'Paramètres',
      'account': 'Compte',
      'preferences': 'Préférences',
      'support': 'Support',
      'edit_profile': 'Modifier le profil',
      'change_password': 'Changer le mot de passe',
      'dark_mode': 'Mode sombre',
      'language': 'Langue',
      'help': 'Aide & Support',
      'about': 'À propos de Darek',
      'logout': 'Déconnexion',
      'save': 'Enregistrer',
      'full_name': 'Nom complet',
      'bio': 'Bio (Parlez-nous de vous)',
      'favorites': 'Mes Favoris',
      'messages': 'Messages',
      'map': 'Carte',
      'calculator': 'Calculatrice',
      'no_props': 'Aucune propriété',
      'be_first': 'Soyez le premier à publier !',
      'no_found': 'Aucune propriété trouvée',
      'try_search': 'Essayez une autre recherche.',
      'login_required': 'Connexion requise',
      'please_login': 'Veuillez vous connecter pour voir vos favoris.',
    };
    final ar = {
      'home': 'الرئيسية',
      'search_hint': 'ابحث عن العقارات...',
      'find_home': 'ابحث عن\nمنزل أحلامك',
      'discover': 'اكتشف أفضل العقارات في تونس',
      'categories': 'الفئات',
      'see_all': 'عرض الكل',
      'featured': 'عقارات مميزة',
      'settings': 'الإعدادات',
      'account': 'الحساب',
      'preferences': 'التفضيلات',
      'support': 'الدعم',
      'edit_profile': 'تعديل الملف الشخصي',
      'change_password': 'تغيير كلمة المرور',
      'dark_mode': 'الوضع المظلم',
      'language': 'اللغة',
      'help': 'المساعدة والدعم',
      'about': 'حول دارك',
      'logout': 'تسجيل الخروج',
      'save': 'حفظ التغييرات',
      'full_name': 'الاسم الكامل',
      'bio': 'نبذة (أخبرنا عن نفسك)',
      'favorites': 'المفضلة',
      'messages': 'الرسائل',
      'map': 'الخريطة',
      'calculator': 'الآلة الحاسبة',
      'no_props': 'لا توجد عقارات',
      'be_first': 'كن أول من ينشر!',
      'no_found': 'لم يتم العثور على عقار',
      'try_search': 'جرب بحثاً آخر.',
      'login_required': 'مطلوب تسجيل الدخول',
      'please_login': 'يرجى تسجيل الدخول لرؤية المفضلة.',
    };

    if (current == 'French') return fr[key] ?? en[key] ?? key;
    if (current == 'Arabic') return ar[key] ?? en[key] ?? key;
    return en[key] ?? key;
  }
}

// --- GLASS CARD ---
class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double radius;
  final double blur;
  final Color? color;
  final Color? borderColor;

  const GlassCard({
    super.key,
    required this.child,
    this.padding,
    this.radius = 24,
    this.blur = 20,
    this.color,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: color ?? kGlassWhite,
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: borderColor ?? kGlassBorder, width: 1),
            boxShadow: const [
              BoxShadow(
                color: kGlassShadow,
                blurRadius: 24,
                offset: Offset(0, 8),
              )
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}

class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final bool loading;
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onTap,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: loading ? null : onTap,
        style: ElevatedButton.styleFrom(
          padding: EdgeInsets.zero,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
          elevation: 0,
        ),
        child: Ink(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [kTealGradientStart, kTealGradientEnd],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: kTeal.withAlpha(80),
                blurRadius: 12,
                offset: const Offset(0, 4),
              )
            ],
          ),
          child: Container(
            alignment: Alignment.center,
            child: loading
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                  )
                : Text(
                    label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
