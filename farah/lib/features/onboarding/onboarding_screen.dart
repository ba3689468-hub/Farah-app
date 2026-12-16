import 'package:flutter/material.dart';
import 'package:farah/core/constants/app_colors.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../auth/presentation/screens/login_screen_farah.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const Color primary = AppColors.primary;
  static const Color textDark = AppColors.textPrimary;
  static const Color textLight = AppColors.textSecondary;

  final PageController _pageController = PageController();
  int _currentPage = 0;

  // ✅ تم ترتيب الصور والنصوص حسب المحتوى المناسب لكل صورة
  final List<Map<String, String>> _pages = const [
    {
      'image': 'assets/icons/onboard_1.jpg', // صورة القاعة الفخمة
      'title': 'أرقى قاعات الأفراح في ليبيا',
      'desc': 'اكتشف قاعات فخمة وتصاميم راقية تليق بليلة العمر، مع تفاصيل كاملة عن السعة والموقع والأسعار.',
    },
    {
      'image': 'assets/icons/onboard_2.jpg', // صورة الهاتف في اليد
      'title': 'تصفح واحجز بسهولة من هاتفك',
      'desc': 'تصفح القاعات والمتاجر، احفظ ما يعجبك في المفضلة، وقارن الخدمات بكل سهولة من مكانك.',
    },
    {
      'image': 'assets/icons/onboard_3.jpg', // صورة طاولة الضيافة مع علامة الصح
      'title': 'خدمات متكاملة وتأكيد فوري',
      'desc': 'أضف خدمات الضيافة والتجهيزات، أكد حجزك بضغطة زر، وتابع كل تفاصيل مناسبتك بكل راحة وأمان.',
    },
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _finishOnboarding() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('onboarding_seen', true);
    } catch (_) {}

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const FarahGlassLoginScreen()),
    );
  }

  void _nextPage() {
    if (_currentPage == _pages.length - 1) {
      _finishOnboarding();
    } else {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLast = _currentPage == _pages.length - 1;

    return Scaffold(
      backgroundColor: const Color(0xFFFFF7FA),
      body: SafeArea(
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Column(
            children: [
              // زر التخطي
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    onPressed: _finishOnboarding,
                    child: const Text(
                      'تخطي',
                      style: TextStyle(
                        fontFamily: 'Tajawal',
                        color: primary,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),

              // الصور والنصوص
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _pages.length,
                  onPageChanged: (i) => setState(() => _currentPage = i),
                  itemBuilder: (context, i) {
                    final page = _pages[i];
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Column(
                        children: [
                          Expanded(
                            child: Container(
                              width: double.infinity,
                              margin: const EdgeInsets.only(top: 8, bottom: 24),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(32),
                                boxShadow: [
                                  BoxShadow(
                                    color: primary.withValues(alpha: 0.18),
                                    blurRadius: 28,
                                    offset: const Offset(0, 12),
                                  ),
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(32),
                                child: Image.asset(
                                  page['image']!,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => Container(
                                    color: primary.withValues(alpha: 0.08),
                                    child: const Center(
                                      child: Icon(Icons.celebration, color: primary, size: 80),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Text(
                            page['title']!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontFamily: 'Tajawal',
                              color: textDark,
                              fontSize: 24,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            page['desc']!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontFamily: 'Tajawal',
                              color: textLight,
                              fontSize: 14,
                              height: 1.6,
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                      ),
                    );
                  },
                ),
              ),

              // مؤشر الصفحات
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_pages.length, (i) {
                  final active = i == _currentPage;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: active ? 26 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: active ? primary : primary.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  );
                }),
              ),

              // زر التالي / ابدأ الآن
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 28),
                child: SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _nextPage,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: Text(
                      isLast ? 'ابدأ الآن' : 'التالي',
                      style: const TextStyle(
                        fontFamily: 'Tajawal',
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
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
