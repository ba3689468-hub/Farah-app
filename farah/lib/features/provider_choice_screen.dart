import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:farah/core/constants/app_colors.dart';

// ⚠️ تأكد من استيراد الملفات الصحيحة للوحات التحكم لديك
// import 'hall_provider_dashboard.dart'; 
// import 'store_provider_dashboard.dart';
// أو إذا كنت لا تزال تستخدم الملفات القديمة:
import 'hall_list_screen.dart'; // كبديل مؤقت للتوجيه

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
      // خلفية متدرجة ناعمة جداً
      backgroundColor: const Color(0xFFFDFCFD),
      body: Stack(
        children: [
          // دوائر زخرفية في الخلفية
          Positioned(
            top: -100, right: -50,
            child: Container(width: 300, height: 300, decoration: BoxDecoration(shape: BoxShape.circle, color: primary.withValues(alpha: 0.05))),
          ),
          Positioned(
            bottom: -50, left: -50,
            child: Container(width: 250, height: 250, decoration: BoxDecoration(shape: BoxShape.circle, color: blueAccent.withValues(alpha: 0.05))),
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 20),
                  
                  // العنوان الرئيسي
                  const Text(
                    'مرحباً بك في فرح! 🎉',
                    style: TextStyle(fontFamily: 'Tajawal', color: textDark, fontSize: 28, fontWeight: FontWeight.w900),
                  ).animate().fadeIn(duration: 400.ms).slideY(begin: -0.2),
                  
                  const SizedBox(height: 12),
                  
                  const Text(
                    'هذا الاختيار سيحدد شكل لوحة التحكم الخاصة بك.\nاختر نشاطك الأساسي للبدء:',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontFamily: 'Tajawal', color: textLight, fontSize: 15, height: 1.6),
                  ).animate().fadeIn(duration: 600.ms).slideY(begin: -0.1),

                  const SizedBox(height: 50),

                  // بطاقة القاعات
                  _buildChoiceCard(
                    context: context,
                    title: 'صاحب قاعة أفراح',
                    subtitle: 'أضف قاعتك، حدد أسعارها، واستقبل الحجوزات',
                    icon: Icons.celebration_rounded,
                    mainColor: primary,
                    darkColor: primaryDark,
                    onTap: () {
                      // ⚠️ هنا توجه صاحب القاعة للوحة القاعات
                      // Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const HallProviderDashboardScreen()));
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('سيتم توجيهك للوحة القاعات')));
                    },
                  ).animate(delay: 200.ms).fadeIn(duration: 500.ms).slideX(begin: 0.1),

                  const SizedBox(height: 24),

                  // بطاقة المتاجر
                  _buildChoiceCard(
                    context: context,
                    title: 'صاحب متجر',
                    subtitle: 'فساتين، ضيافة، تجميل... أنشئ متجرك وأضف منتجاتك',
                    icon: Icons.storefront_rounded,
                    mainColor: blueAccent,
                    darkColor: blueDark,
                    onTap: () {
                       // ⚠️ هنا توجه صاحب المتجر للوحة المتاجر
                       // Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const StoreProviderDashboardScreen()));
                       ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('سيتم توجيهك للوحة المتاجر')));
                    },
                  ).animate(delay: 400.ms).fadeIn(duration: 500.ms).slideX(begin: -0.1),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ✅ تصميم البطاقة الحديثة
  Widget _buildChoiceCard({
    required BuildContext context,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color mainColor,
    required Color darkColor,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(28),
        splashColor: mainColor.withValues(alpha: 0.1),
        highlightColor: mainColor.withValues(alpha: 0.05),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
            // ظل ملون ناعم جداً
            boxShadow: [
              BoxShadow(
                color: mainColor.withValues(alpha: 0.08),
                blurRadius: 30,
                spreadRadius: 2,
                offset: const Offset(0, 10),
              ),
            ],
            border: Border.all(color: mainColor.withValues(alpha: 0.1), width: 1.5),
          ),
          child: Row(
            children: [
              // أيقونة بتصميم ثلاثي الأبعاد
              Container(
                width: 75,
                height: 75,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [mainColor, darkColor],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: [
                    BoxShadow(
                      color: mainColor.withValues(alpha: 0.3),
                      blurRadius: 15,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Icon(icon, color: Colors.white, size: 36),
              ),
              
              const SizedBox(width: 20),
              
              // النصوص
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontFamily: 'Tajawal',
                        color: textDark,
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontFamily: 'Tajawal',
                        color: textLight,
                        fontSize: 13,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              
              // سهم للإشارة إلى إمكانية الضغط
              Icon(Icons.arrow_forward_ios_rounded, color: mainColor.withValues(alpha: 0.5), size: 20),
            ],
          ),
        ),
      ),
    );
  }
}
