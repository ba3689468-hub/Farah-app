import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:farah/core/constants/app_colors.dart';

// ✅ استدعاء اللوحتين الجديدتين
import 'hall_provider_dashboard.dart'; 
import 'store_provider_dashboard.dart'; 

class ProviderChoiceScreen extends StatelessWidget {
  const ProviderChoiceScreen({super.key});

  static const Color primary = AppColors.primary;
  static const Color primaryDark = AppColors.primaryDark;
  static const Color textDark = AppColors.textPrimary;
  static const Color textLight = AppColors.textSecondary;
  static const Color blueAccent = Color(0xFF1976D2);
  static const Color blueDark = Color(0xFF0D47A1);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDFCFD),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 20),
              const Text('مرحباً بك في فرح! 🎉', style: TextStyle(fontFamily: 'Tajawal', color: textDark, fontSize: 28, fontWeight: FontWeight.w900)),
              const SizedBox(height: 12),
              const Text('اختر نشاطك الأساسي للبدء:', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Tajawal', color: textLight, fontSize: 15)),
              const SizedBox(height: 50),

              // بطاقة القاعات
              _buildChoiceCard(
                title: 'صاحب قاعة أفراح',
                subtitle: 'أضف قاعتك، حدد أسعارها، واستقبل الحجوزات',
                icon: Icons.celebration_rounded,
                mainColor: primary,
                darkColor: primaryDark,
                onTap: () {
                  // ✅ هنا نوجهه لملف لوحة القاعات
                  Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const HallProviderDashboardScreen()));
                },
              ),

              const SizedBox(height: 24),

              // بطاقة المتاجر
              _buildChoiceCard(
                title: 'صاحب متجر',
                subtitle: 'فساتين، ضيافة، تجميل... أنشئ متجرك',
                icon: Icons.storefront_rounded,
                mainColor: blueAccent,
                darkColor: blueDark,
                onTap: () {
                   // ✅ هنا نوجهه لملف لوحة المتاجر
                   Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const StoreProviderDashboardScreen()));
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChoiceCard({required String title, required String subtitle, required IconData icon, required Color mainColor, required Color darkColor, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [BoxShadow(color: mainColor.withValues(alpha: 0.1), blurRadius: 20, offset: const Offset(0, 10))],
        ),
        child: Row(
          children: [
            Container(
              width: 70, height: 70,
              decoration: BoxDecoration(gradient: LinearGradient(colors: [mainColor, darkColor]), borderRadius: BorderRadius.circular(20)),
              child: Icon(icon, color: Colors.white, size: 35),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontFamily: 'Tajawal', color: textDark, fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  Text(subtitle, style: const TextStyle(fontFamily: 'Tajawal', color: textLight, fontSize: 12)),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded, color: Colors.grey, size: 18),
          ],
        ),
      ),
    );
  }
}
