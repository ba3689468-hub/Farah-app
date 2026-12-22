import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:farah/core/constants/app_colors.dart';
import 'package:farah/features/auth/presentation/screens/login_screen_farah.dart';
import 'package:farah/features/edit_profile_screen.dart';
import 'package:farah/features/notifications_screen.dart';
import 'store_management_screen.dart';
import 'store_orders_screen.dart';
import 'store_profits_screen.dart';

class StoreProviderDashboardScreen extends StatefulWidget {
  const StoreProviderDashboardScreen({super.key});
  @override
  State<StoreProviderDashboardScreen> createState() => _StoreProviderDashboardScreenState();
}

class _StoreProviderDashboardScreenState extends State<StoreProviderDashboardScreen> {
  static const Color primary = AppColors.primary;
  static const Color primaryDark = AppColors.primaryDark;
  static const Color textDark = AppColors.textPrimary;
  static const Color textLight = AppColors.textSecondary;

  int _currentTab = 0;
  late Future<Map<String, dynamic>> _dataFuture;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    setState(() {
      _dataFuture = _fetchStoreData();
    });
  }

  Future<Map<String, dynamic>> _fetchStoreData() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) throw 'يجب تسجيل الدخول';

    final storeSnap = await FirebaseFirestore.instance
        .collection('stores')
        .where('providerId', isEqualTo: uid)
        .get();
    final List<QueryDocumentSnapshot> stores = storeSnap.docs;

    int productsCount = 0;
    if (stores.isNotEmpty) {
      final storeIds = stores.map((d) => d.id).toList();
      for (int i = 0; i < storeIds.length; i += 10) {
        final end = (i + 10 > storeIds.length) ? storeIds.length : i + 10;
        final chunk = storeIds.sublist(i, end);
        final prodSnap = await FirebaseFirestore.instance
            .collection('products')
            .where('storeId', whereIn: chunk)
            .get();
        productsCount += prodSnap.docs.length;
      }
    }

    // عدد الطلبات الجديدة لعرضه كشارة في التبويب
    final ordersSnap = await FirebaseFirestore.instance
        .collection('orders')
        .where('providerId', isEqualTo: uid)
        .where('status', isEqualTo: 'new')
        .get();
    final int newOrdersCount = ordersSnap.docs.length;

    return {
      'storesCount': stores.length,
      'productsCount': productsCount,
      'newOrdersCount': newOrdersCount,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: IndexedStack(
          index: _currentTab,
          children: [
            _buildHomeTab(),
            const StoreOrdersScreen(),
            const StoreManagementScreen(),
            const StoreProfitsScreen(),
            const _StoreProfileTab(),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildHomeTab() {
    return FutureBuilder<Map<String, dynamic>>(
      future: _dataFuture,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: primary));
        }

        final storesCount = snap.data?['storesCount'] ?? 0;
        final productsCount = snap.data?['productsCount'] ?? 0;
        final newOrdersCount = snap.data?['newOrdersCount'] ?? 0;

        return RefreshIndicator(
          onRefresh: () async => _loadData(),
          color: primary,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: [primary, primaryDark]),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(Icons.local_mall, color: Colors.white, size: 22),
                    ),
                    const SizedBox(width: 12),
                    const Text('لوحة المتجر',
                      style: TextStyle(fontFamily: 'Tajawal', color: textDark, fontSize: 22, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 24),

                // الإحصائيات
                Row(
                  children: [
                    _buildStatCard(Icons.store, 'المتاجر', '$storesCount', Colors.blue),
                    const SizedBox(width: 12),
                    _buildStatCard(Icons.inventory, 'المنتجات', '$productsCount', Colors.purple),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _buildStatCard(Icons.receipt_long_rounded, 'طلبات جديدة', '$newOrdersCount', Colors.orange),
                    const SizedBox(width: 12),
                    _buildStatCard(Icons.trending_up_rounded, 'الأرباح', '...', Colors.green),
                  ],
                ),
                const SizedBox(height: 24),

                // بطاقة الدعوة
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [primary, primaryDark],
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                    ),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text('إدارة متجرك بسهولة',
                        style: TextStyle(fontFamily: 'Tajawal', color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      const Text('أضف منتجاتك، وعدل بيانات متجرك لجذب المزيد من الزبائن.',
                        textAlign: TextAlign.right,
                        style: TextStyle(fontFamily: 'Tajawal', color: Colors.white70, fontSize: 13, height: 1.5)),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: () => setState(() => _currentTab = 2),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: primary,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                        ),
                        child: const Text('إدارة المتاجر والمنتجات',
                          style: TextStyle(fontFamily: 'Tajawal', fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatCard(IconData icon, String title, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 30),
            const SizedBox(height: 10),
            Text(value,
              style: const TextStyle(fontFamily: 'Tajawal', fontSize: 24, fontWeight: FontWeight.bold, color: textDark)),
            Text(title,
              style: const TextStyle(fontFamily: 'Tajawal', fontSize: 13, color: textLight)),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNav() {
    final items = [
      {'icon': Icons.dashboard_outlined, 'active': Icons.dashboard, 'label': 'الرئيسية'},
      {'icon': Icons.receipt_long_outlined, 'active': Icons.receipt_long_rounded, 'label': 'الطلبات'},
      {'icon': Icons.storefront_outlined, 'active': Icons.storefront, 'label': 'متاجري'},
      {'icon': Icons.trending_up_outlined, 'active': Icons.trending_up_rounded, 'label': 'الأرباح'},
      {'icon': Icons.person_outline, 'active': Icons.person, 'label': 'حسابي'},
    ];
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [BoxShadow(color: primary.withValues(alpha: 0.12),
          blurRadius: 25, offset: const Offset(0, 8))],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: List.generate(items.length, (i) {
          final active = i == _currentTab;
          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _currentTab = i),
              behavior: HitTestBehavior.opaque,
              child: Center(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  padding: EdgeInsets.symmetric(horizontal: active ? 10 : 6, vertical: 8),
                  decoration: BoxDecoration(
                    gradient: active ? const LinearGradient(colors: [primary, primaryDark]) : null,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        active ? items[i]['active'] as IconData : items[i]['icon'] as IconData,
                        color: active ? Colors.white : textLight,
                        size: 20,
                      ),
                      if (active) ...[
                        const SizedBox(width: 5),
                        Flexible(
                          child: Text(
                            items[i]['label'] as String,
                            style: const TextStyle(
                              fontFamily: 'Tajawal',
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

// ═══════════════════════════════════════════════
// شاشة حسابي الخاصة بمزود المتاجر (كما هي)
// ═══════════════════════════════════════════════
class _StoreProfileTab extends StatefulWidget {
  const _StoreProfileTab();
  @override
  State<_StoreProfileTab> createState() => _StoreProfileTabState();
}

class _StoreProfileTabState extends State<_StoreProfileTab> {
  static const Color primary = AppColors.primary;
  static const Color primaryDark = AppColors.primaryDark;
  static const Color textDark = AppColors.textPrimary;
  static const Color textLight = AppColors.textSecondary;

  late Future<DocumentSnapshot> _userFuture;
  final String? _uid = FirebaseAuth.instance.currentUser?.uid;

  @override
  void initState() {
    super.initState();
    _userFuture = FirebaseFirestore.instance.collection('users').doc(_uid).get();
  }

  Future<void> _logout() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('تسجيل الخروج', style: TextStyle(fontFamily: 'Tajawal')),
        content: const Text('هل أنت متأكد؟', style: TextStyle(fontFamily: 'Tajawal')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false),
            child: const Text('إلغاء', style: TextStyle(fontFamily: 'Tajawal'))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('خروج', style: TextStyle(fontFamily: 'Tajawal', color: Colors.white)),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await FirebaseAuth.instance.signOut();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(context,
      MaterialPageRoute(builder: (_) => const FarahGlassLoginScreen()), (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<DocumentSnapshot>(
      future: _userFuture,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: primary));
        }
        if (!snap.hasData || !snap.data!.exists) {
          return const Center(child: Text('تعذر تحميل البيانات',
            style: TextStyle(fontFamily: 'Tajawal')));
        }

        final user = snap.data!.data() as Map<String, dynamic>;
        final name = user['fullName'] ?? 'مزود خدمة';
        final phone = user['phone'] ?? '';

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const SizedBox(height: 20),
              Container(
                width: 90, height: 90,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(colors: [primary, primaryDark]),
                ),
                child: const Icon(Icons.local_mall, size: 45, color: Colors.white),
              ),
              const SizedBox(height: 16),
              Text(name,
                style: const TextStyle(fontFamily: 'Tajawal', color: textDark, fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [primary, primaryDark]),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text('مزود متجر',
                  style: TextStyle(fontFamily: 'Tajawal', color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 30),

              _buildMenuItem(Icons.notifications_outlined, 'الإشعارات', () =>
                Navigator.push(context, MaterialPageRoute(builder: (_) => const NotificationsScreen()))),
              _buildMenuItem(Icons.edit_outlined, 'تعديل الملف الشخصي', () =>
                Navigator.push(context, MaterialPageRoute(builder: (_) => const EditProfileScreen()))),

              const SizedBox(height: 40),

              GestureDetector(
                onTap: _logout,
                child: Container(
                  width: double.infinity, height: 50,
                  decoration: BoxDecoration(
                    color: Colors.red.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.redAccent.withValues(alpha: 0.3)),
                  ),
                  child: const Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.logout, color: Colors.redAccent, size: 20),
                        SizedBox(width: 8),
                        Text('تسجيل الخروج',
                          style: TextStyle(fontFamily: 'Tajawal', color: Colors.redAccent, fontSize: 15, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 50),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMenuItem(IconData icon, String title, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 10, offset: const Offset(0, 4))],
          ),
          child: Row(
            children: [
              Container(
                width: 40, height: 40,
                decoration: BoxDecoration(
                  color: primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: primary, size: 20),
              ),
              const SizedBox(width: 16),
              Expanded(child: Text(title,
                style: const TextStyle(fontFamily: 'Tajawal', color: textDark, fontSize: 15, fontWeight: FontWeight.bold))),
              const Icon(Icons.arrow_forward_ios, color: textLight, size: 14),
            ],
          ),
        ),
      ),
    );
  }
}
