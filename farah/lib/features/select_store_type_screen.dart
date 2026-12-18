import 'package:flutter/material.dart';
import 'package:farah/core/constants/app_colors.dart';
import 'add_edit_store_screen.dart';
import 'store_provider_dashboard.dart';

class SelectStoreTypeScreen extends StatefulWidget {
  final bool fromOnboarding;
  const SelectStoreTypeScreen({super.key, this.fromOnboarding = false});

  @override
  State<SelectStoreTypeScreen> createState() => _SelectStoreTypeScreenState();
}

class _SelectStoreTypeScreenState extends State<SelectStoreTypeScreen> {
  static const Color primary = AppColors.primary;
  static const Color primaryDark = AppColors.primaryDark;
  static const Color textDark = AppColors.textPrimary;
  static const Color textLight = AppColors.textSecondary;

  final List<Map<String, dynamic>> _storeTypes = const [
    {'name': 'فساتين', 'image': 'assets/icons/dress.png', 'color': Color(0xFFF48FB1)},
    {'name': 'تجميل', 'image': 'assets/icons/cosmetic-factory.png', 'color': Color(0xFFEC407A)},
    {'name': 'ديكور', 'image': 'assets/icons/wedding-arch.png', 'color': Color(0xFF9C27B0)},
    {'name': 'ضيافة', 'image': 'assets/icons/food-tray.png', 'color': Color(0xFFBA68C8)},
    {'name': 'متاجر', 'image': 'assets/icons/shop.png', 'color': Color(0xFFC2185B)},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: textDark),
        title: const Text(
          'اختر نوع المتجر',
          style: TextStyle(fontFamily: 'Tajawal', color: textDark, fontWeight: FontWeight.bold, fontSize: 20),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Text(
              'ما هو تخصص متجرك؟',
              style: TextStyle(fontFamily: 'Tajawal', color: textDark, fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'اختر القسم المناسب ليظهر متجرك للزبائن في المكان الصحيح.',
              textAlign: TextAlign.center,
              style: TextStyle(fontFamily: 'Tajawal', color: textLight, fontSize: 14, height: 1.5),
            ),
            const SizedBox(height: 30),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 1.1,
              ),
              itemCount: _storeTypes.length,
              itemBuilder: (context, index) => _buildTypeCard(_storeTypes[index]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTypeCard(Map<String, dynamic> type) {
    final color = type['color'] as Color;

    return GestureDetector(
      onTap: () async {
        final result = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => AddEditStoreScreen(initialType: type['name']),
          ),
        );

        if (result == true && mounted) {
          if (widget.fromOnboarding) {
            // ✅ وضع التسجيل: بعد حفظ المتجر ننتقل إلى لوحة المتجر
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const StoreProviderDashboardScreen()),
            );
          } else {
            // ✅ وضع إدارة المتاجر: نرجع true لتحديث قائمة المتاجر
            Navigator.pop(context, true);
          }
        }
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: color.withValues(alpha: 0.25), width: 1.5),
          boxShadow: [
            BoxShadow(color: color.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 4)),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 70, height: 70,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Image.asset(
                type['image'] as String,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => Icon(Icons.image_not_supported, color: color, size: 30),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              type['name'] as String,
              style: const TextStyle(
                fontFamily: 'Tajawal',
                color: textDark,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
