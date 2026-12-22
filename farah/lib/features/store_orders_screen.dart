import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'package:farah/core/constants/app_colors.dart';

class StoreOrdersScreen extends StatefulWidget {
  const StoreOrdersScreen({super.key});

  @override
  State<StoreOrdersScreen> createState() => _StoreOrdersScreenState();
}

class _StoreOrdersScreenState extends State<StoreOrdersScreen> {
  static const Color primary = AppColors.primary;
  static const Color primaryDark = AppColors.primaryDark;
  static const Color textDark = AppColors.textPrimary;
  static const Color textLight = AppColors.textSecondary;

  String _filter = 'all';
  final String? _uid = FirebaseAuth.instance.currentUser?.uid;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          _buildAppBar(),
          _buildFilterTabs(),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('orders')
                  .where('providerId', isEqualTo: _uid)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: primary));
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return _buildEmpty();
                }

                final allOrders = snapshot.data!.docs.toList();
                allOrders.sort((a, b) {
                  final aT = (a.data() as Map)['createdAt'] as Timestamp?;
                  final bT = (b.data() as Map)['createdAt'] as Timestamp?;
                  if (aT == null || bT == null) return 0;
                  return bT.compareTo(aT);
                });

                final filtered = _filter == 'all'
                    ? allOrders
                    : allOrders.where((o) => (o.data() as Map)['status'] == _filter).toList();

                if (filtered.isEmpty) {
                  return Center(
                    child: Text('لا توجد طلبات في هذا القسم',
                      style: const TextStyle(fontFamily: 'Tajawal', color: textLight, fontSize: 14)),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: filtered.length,
                  itemBuilder: (context, i) {
                    final order = filtered[i].data() as Map<String, dynamic>;
                    order['_id'] = filtered[i].id;
                    return _buildOrderCard(order);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [primary, primaryDark]),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.receipt_long_rounded, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 12),
          const Text('الطلبات',
            style: TextStyle(fontFamily: 'Tajawal', color: textDark, fontSize: 22, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildFilterTabs() {
    final tabs = [
      {'key': 'all', 'label': 'الكل', 'icon': Icons.list_alt},
      {'key': 'new', 'label': 'جديد', 'icon': Icons.fiber_new},
      {'key': 'processing', 'label': 'قيد التجهيز', 'icon': Icons.hourglass_top},
      {'key': 'shipped', 'label': 'تم الشحن', 'icon': Icons.local_shipping_outlined},
      {'key': 'completed', 'label': 'مكتمل', 'icon': Icons.check_circle_outline},
      {'key': 'cancelled', 'label': 'ملغى', 'icon': Icons.cancel_outlined},
    ];

    return SizedBox(
      height: 45,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: tabs.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final t = tabs[i];
          final active = t['key'] == _filter;
          return GestureDetector(
            onTap: () => setState(() => _filter = t['key'] as String),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                gradient: active ? const LinearGradient(colors: [primary, primaryDark]) : null,
                color: active ? null : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: active ? Colors.transparent : primary.withValues(alpha: 0.15)),
              ),
              child: Row(
                children: [
                  Icon(t['icon'] as IconData, color: active ? Colors.white : primary, size: 14),
                  const SizedBox(width: 6),
                  Text(t['label'] as String,
                    style: TextStyle(fontFamily: 'Tajawal', color: active ? Colors.white : textDark,
                      fontSize: 12, fontWeight: active ? FontWeight.bold : FontWeight.w500)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildOrderCard(Map<String, dynamic> order) {
    final customerName = order['customerName'] ?? 'عميل';
    final customerPhone = order['customerPhone'] ?? '';
    final total = (order['totalPrice'] ?? 0).toDouble();
    final net = (order['providerNet'] ?? 0).toDouble();
    final status = order['status'] ?? 'new';
    final items = order['items'] as List? ?? [];
    final createdAt = order['createdAt'] is Timestamp
        ? (order['createdAt'] as Timestamp).toDate()
        : DateTime.now();
    final statusInfo = _statusInfo(status);
    final statusColor = statusInfo['color'] as Color;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [BoxShadow(color: primary.withValues(alpha: 0.05), blurRadius: 12, offset: const Offset(0, 5))],
        border: Border.all(color: statusColor.withValues(alpha: 0.3), width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(customerName,
                      style: const TextStyle(fontFamily: 'Tajawal', color: textDark, fontSize: 15, fontWeight: FontWeight.bold)),
                    if (customerPhone.isNotEmpty)
                      Text(customerPhone,
                        style: const TextStyle(fontFamily: 'Tajawal', color: textLight, fontSize: 11)),
                    const SizedBox(height: 2),
                    Text(DateFormat('yyyy/MM/dd - hh:mm a').format(createdAt),
                      style: const TextStyle(fontFamily: 'Tajawal', color: textLight, fontSize: 11)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(statusInfo['icon'] as IconData, color: statusColor, size: 12),
                    const SizedBox(width: 4),
                    Text(statusInfo['label'] as String,
                      style: TextStyle(fontFamily: 'Tajawal', color: statusColor, fontSize: 11, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 12),

          if (items.isNotEmpty) ...[
            ...items.take(3).map((it) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: [
                  const Icon(Icons.shopping_bag_outlined, color: textLight, size: 14),
                  const SizedBox(width: 6),
                  Expanded(child: Text('${it['name']} × ${it['qty']}',
                    style: const TextStyle(fontFamily: 'Tajawal', color: textDark, fontSize: 12))),
                  Text('${(it['price'] ?? 0) * (it['qty'] ?? 1)} د.ل',
                    style: const TextStyle(fontFamily: 'Tajawal', color: textLight, fontSize: 11)),
                ],
              ),
            )),
            if (items.length > 3)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text('+ ${items.length - 3} منتجات أخرى',
                  style: const TextStyle(fontFamily: 'Tajawal', color: textLight, fontSize: 11)),
              ),
            const SizedBox(height: 8),
          ],

          Row(
            children: [
              Expanded(child: _infoPair('الإجمالي', '${total.toStringAsFixed(0)} د.ل')),
              Expanded(child: _infoPair('صافي ربحك', '${net.toStringAsFixed(0)} د.ل', highlight: true)),
            ],
          ),

          const SizedBox(height: 12),
          _buildStatusActions(order['_id'] as String, status),
        ],
      ),
    );
  }

  Widget _infoPair(String label, String value, {bool highlight = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontFamily: 'Tajawal', color: textLight, fontSize: 10)),
        const SizedBox(height: 2),
        Text(value,
          style: TextStyle(fontFamily: 'Tajawal', color: highlight ? primary : textDark,
            fontSize: 14, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildStatusActions(String orderId, String status) {
    if (status == 'new') {
      return Row(
        children: [
          Expanded(child: _actionButton('إلغاء', Colors.redAccent, () => _updateStatus(orderId, 'cancelled'))),
          const SizedBox(width: 8),
          Expanded(flex: 2, child: _actionButton('قبول الطلب', Colors.green, () => _updateStatus(orderId, 'processing'))),
        ],
      );
    }
    if (status == 'processing') {
      return _actionButton('تم الشحن', Colors.blue, () => _updateStatus(orderId, 'shipped'), full: true);
    }
    if (status == 'shipped') {
      return _actionButton('إتمام الطلب ✓', Colors.green, () => _updateStatus(orderId, 'completed'), full: true);
    }
    return const SizedBox();
  }

  Widget _actionButton(String label, Color color, VoidCallback onTap, {bool full = false}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 11),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.35)),
        ),
        child: Center(
          child: Text(label,
            style: TextStyle(fontFamily: 'Tajawal', color: color, fontSize: 13, fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }

  Future<void> _updateStatus(String orderId, String newStatus) async {
    try {
      await FirebaseFirestore.instance.collection('orders').doc(orderId).update({
        'status': newStatus,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✅ تم تحديث حالة الطلب',
            style: TextStyle(fontFamily: 'Tajawal')), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ: $e',
            style: const TextStyle(fontFamily: 'Tajawal')), backgroundColor: Colors.redAccent),
        );
      }
    }
  }

  Map<String, dynamic> _statusInfo(String status) {
    switch (status) {
      case 'processing': return {'label': 'قيد التجهيز', 'color': Colors.orange, 'icon': Icons.hourglass_top};
      case 'shipped': return {'label': 'تم الشحن', 'color': Colors.blue, 'icon': Icons.local_shipping_outlined};
      case 'completed': return {'label': 'مكتمل', 'color': Colors.green, 'icon': Icons.check_circle_outline};
      case 'cancelled': return {'label': 'ملغى', 'color': Colors.redAccent, 'icon': Icons.cancel_outlined};
      default: return {'label': 'جديد', 'color': primary, 'icon': Icons.fiber_new};
    }
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.receipt_long_outlined, size: 80, color: primary.withValues(alpha: 0.25)),
          const SizedBox(height: 16),
          const Text('لا توجد طلبات شراء حتى الآن',
            style: TextStyle(fontFamily: 'Tajawal', color: textDark, fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text('ستظهر طلبات العملاء هنا عند إتمامهم الشراء من متجرك',
            textAlign: TextAlign.center,
            style: TextStyle(fontFamily: 'Tajawal', color: textLight, fontSize: 12)),
        ],
      ),
    );
  }
}
