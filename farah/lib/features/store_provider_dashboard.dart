import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:farah/core/constants/app_colors.dart';
import 'auth/presentation/screens/login_screen_farah.dart';
import 'store_management_screen.dart'; 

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

    final storeSnap = await FirebaseFirestore.instance.collection('stores').where('providerId', isEqualTo: uid).get();
    final List<QueryDocumentSnapshot> stores = storeSnap.docs;
    
    int productsCount = 0;
    if (stores.isNotEmpty) {
      final storeIds = stores.map((d) => d.id).toList();
      for (int i = 0; i < storeIds.length; i += 10) {
        final end = (i + 10 > storeIds.length) ? storeIds.length : i + 10;
        final chunk = storeIds.sublist(i, end);
        final prodSnap = await FirebaseFirestore.instance.collection('products').where('storeId', whereIn: chunk).get();
        productsCount += prodSnap.docs.length;
      }
    }
    return {'storesCount': stores.length, 'productsCount': productsCount};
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
            const StoreManagementScreen(),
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
        if (snap.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator(color: primary));
        final storesCount = snap.data?['storesCount'] ?? 0;
        final productsCount = snap.data?['productsCount'] ?? 0;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(gradient: const LinearGradient(colors: [primary, primaryDark]), borderRadius: BorderRadius.circular(14)), child: const Icon(Icons.local_mall, color: Colors.white, size: 22)), const SizedBox(width: 12), const Text('لوحة المتجر', style: TextStyle(fontFamily: 'Tajawal', color: textDark, fontSize: 22, fontWeight: FontWeight.bold))]),
              const SizedBox(height: 24),
              Row(children: [_buildStatCard(Icons.store, 'المتاجر', '$storesCount', Colors.blue), const SizedBox(width: 16), _buildStatCard(Icons.inventory, 'المنتجات', '$productsCount', Colors.purple)]),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(gradient: const LinearGradient(colors: [primary, primaryDark], begin: Alignment.topRight, end: Alignment.bottomLeft), borderRadius: BorderRadius.circular(24)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text('إدارة متجرك بسهولة', style: TextStyle(fontFamily: 'Tajawal', color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    const Text('أضف منتجاتك، وعدل بيانات متجرك لجذب المزيد من الزبائن.', textAlign: TextAlign.right, style: TextStyle(fontFamily: 'Tajawal', color: Colors.white70, fontSize: 13, height: 1.5)),
                    const SizedBox(height: 20),
                    ElevatedButton(onPressed: () => setState(() => _currentTab = 1), style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: primary, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))), child: const Text('إدارة المتاجر والمنتجات', style: TextStyle(fontFamily: 'Tajawal', fontWeight: FontWeight.bold))),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatCard(IconData icon, String title, String value, Color color) {
    return Expanded(child: Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10, offset: const Offset(0, 4))]), child: Column(children: [Icon(icon, color: color, size: 30), const SizedBox(height: 10), Text(value, style: const TextStyle(fontFamily: 'Tajawal', fontSize: 24, fontWeight: FontWeight.bold, color: textDark)), Text(title, style: const TextStyle(fontFamily: 'Tajawal', fontSize: 14, color: textLight))])));
  }

  Widget _buildBottomNav() {
    final items = [
      {'icon': Icons.dashboard_outlined, 'active': Icons.dashboard, 'label': 'الرئيسية'},
      {'icon': Icons.storefront_outlined, 'active': Icons.storefront, 'label': 'متاجري'},
      {'icon': Icons.person_outline, 'active': Icons.person, 'label': 'حسابي'},
    ];
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(28), boxShadow: [BoxShadow(color: primary.withValues(alpha: 0.12), blurRadius: 25, offset: const Offset(0, 8))]),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: List.generate(items.length, (i) {
          final active = i == _currentTab;
          return GestureDetector(
            onTap: () => setState(() => _currentTab = i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              padding: EdgeInsets.symmetric(horizontal: active ? 16 : 12, vertical: 10),
              decoration: BoxDecoration(gradient: active ? const LinearGradient(colors: [primary, primaryDark]) : null, borderRadius: BorderRadius.circular(20)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [Icon(active ? items[i]['active'] as IconData : items[i]['icon'] as IconData, color: active ? Colors.white : textLight, size: 22), if (active) ...[const SizedBox(width: 8), Text(items[i]['label'] as String, style: const TextStyle(fontFamily: 'Tajawal', color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold))]]),
            ),
          );
        }),
      ),
    );
  }
}

class _StoreProfileTab extends StatefulWidget {
  const _StoreProfileTab();
  @override
  State<_StoreProfileTab> createState() => _StoreProfileTabState();
}

class _StoreProfileTabState extends State<_StoreProfileTab> {
  static const Color primary = AppColors.primary;
  static const Color primaryDark = AppColors.primaryDark;
  static const Color textDark = AppColors.textPrimary;
  late Future<DocumentSnapshot> _userFuture;

  @override
  void initState() {
    super.initState();
    _userFuture = FirebaseFirestore.instance.collection('users').doc(FirebaseAuth.instance.currentUser?.uid).get();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<DocumentSnapshot>(
      future: _userFuture,
      builder: (context, snap) {
        if (!snap.hasData) return const Center(child: CircularProgressIndicator(color: primary));
        final user = snap.data!.data() as Map<String, dynamic>?;
        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const SizedBox(height: 20),
              Container(width: 90, height: 90, decoration: const BoxDecoration(shape: BoxShape.circle, gradient: LinearGradient(colors: [primary, primaryDark])), child: const Icon(Icons.local_mall, size: 45, color: Colors.white)),
              const SizedBox(height: 16),
              Text(user?['fullName'] ?? 'مزود', style: const TextStyle(fontFamily: 'Tajawal', color: textDark, fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 30),
              ElevatedButton(onPressed: () async { await FirebaseAuth.instance.signOut(); if (mounted) Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const FarahGlassLoginScreen()), (route) => false); }, style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent), child: const Text('تسجيل الخروج', style: TextStyle(fontFamily: 'Tajawal'))),
            ],
          ),
        );
      },
    );
  }
}
