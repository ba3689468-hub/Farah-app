import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:farah/core/constants/app_colors.dart';
import 'store_products_screen.dart';
import 'add_edit_store_screen.dart';

class StoreManagementScreen extends StatefulWidget {
  const StoreManagementScreen({super.key});

  @override
  State<StoreManagementScreen> createState() => _StoreManagementScreenState();
}

class _StoreManagementScreenState extends State<StoreManagementScreen> {
  static const Color primary = AppColors.primary;
  static const Color textDark = AppColors.textPrimary;
  static const Color textLight = AppColors.textSecondary;

  final String? _uid = FirebaseAuth.instance.currentUser?.uid;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        title: const Text('إدارة المتاجر', style: TextStyle(fontFamily: 'Tajawal', fontWeight: FontWeight.bold)),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.add, size: 28),
            onPressed: () async {
              final result = await Navigator.push(context, MaterialPageRoute(builder: (_) => const AddEditStoreScreen()));
              if (result == true && mounted) setState(() {});
            },
          )
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('stores').where('providerId', isEqualTo: _uid).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator(color: primary));
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return _buildEmptyState();

          final stores = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: stores.length,
            itemBuilder: (context, i) {
              final store = stores[i].data() as Map<String, dynamic>;
              store['_id'] = stores[i].id;
              return _buildStoreCard(store);
            },
          );
        },
      ),
    );
  }

  Widget _buildStoreCard(Map<String, dynamic> store) {
    final name = store['name'] ?? 'متجر';
    final category = store['category'] ?? 'تصنيف';
    final city = store['city'] ?? 'مدينة';
    final logo = store['logo'];

    return GestureDetector(
      onTap: () {
        Navigator.push(context, MaterialPageRoute(builder: (_) => StoreProductsScreen(storeId: store['_id'], storeName: name)));
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10, offset: const Offset(0, 4))]),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: SizedBox(
                      width: 60, height: 60,
                      child: (logo != null && logo.toString().isNotEmpty)
                          ? Image.network(logo.toString(), fit: BoxFit.cover, errorBuilder: (_, __, ___) => _placeholder())
                          : _placeholder(),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(name, style: const TextStyle(fontFamily: 'Tajawal', color: textDark, fontSize: 16, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Text(category, style: const TextStyle(fontFamily: 'Tajawal', color: Colors.blue, fontSize: 12, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.location_on, color: textLight, size: 12),
                            const SizedBox(width: 4),
                            Text(city, style: const TextStyle(fontFamily: 'Tajawal', color: textLight, fontSize: 11)),
                          ],
                        )
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.edit, color: textLight, size: 20),
                    onPressed: () async {
                      final result = await Navigator.push(context, MaterialPageRoute(builder: (_) => AddEditStoreScreen(storeData: store)));
                      if (result == true && mounted) setState(() {});
                    },
                  )
                ],
              ),
            ),
            Divider(height: 1, color: Colors.grey.shade100),
            Padding(
              padding: const EdgeInsets.all(12),
              child: GestureDetector(
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => StoreProductsScreen(storeId: store['_id'], storeName: name)));
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(color: primary.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(12)),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.inventory_2_outlined, color: primary, size: 18),
                      SizedBox(width: 8),
                      Text('إدارة المنتجات', style: TextStyle(fontFamily: 'Tajawal', color: primary, fontSize: 13, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _placeholder() => Container(color: primary.withValues(alpha: 0.1), child: const Icon(Icons.store, color: primary));

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.storefront_outlined, size: 80, color: primary.withValues(alpha: 0.2)),
          const SizedBox(height: 16),
          const Text('لا توجد متاجر مسجلة', style: TextStyle(fontFamily: 'Tajawal', color: textDark, fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text('اضغط على علامة + في الأعلى لإضافة متجر', style: TextStyle(fontFamily: 'Tajawal', color: textLight, fontSize: 13)),
        ],
      ),
    );
  }
}
