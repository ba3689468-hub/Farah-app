import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:farah/core/constants/app_colors.dart';

class StoreProfitsScreen extends StatefulWidget {
  const StoreProfitsScreen({super.key});

  @override
  State<StoreProfitsScreen> createState() => _StoreProfitsScreenState();
}

class _StoreProfitsScreenState extends State<StoreProfitsScreen> {
  static const Color primary = AppColors.primary;
  static const Color primaryDark = AppColors.primaryDark;
  static const Color textDark = AppColors.textPrimary;
  static const Color textLight = AppColors.textSecondary;

  final String? _uid = FirebaseAuth.instance.currentUser?.uid;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('orders')
            .where('providerId', isEqualTo: _uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: primary));
          }

          double totalSales = 0;
          double totalProfits = 0;
          double totalCommission = 0;
          int completedOrders = 0;
          int pendingOrders = 0;

          if (snapshot.hasData) {
            for (var doc in snapshot.data!.docs) {
              final d = doc.data() as Map<String, dynamic>;
              final status = d['status'] ?? 'new';
              final total = (d['totalPrice'] ?? 0).toDouble();
              final net = (d['providerNet'] ?? 0).toDouble();
              final commission = (d['commission'] ?? 0).toDouble();

              if (status == 'completed') {
                completedOrders++;
                totalSales += total;
                totalProfits += net;
                totalCommission += commission;
              } else if (status != 'cancelled') {
                pendingOrders++;
              }
            }
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(),
                const SizedBox(height: 20),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [primary, primaryDark],
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                    ),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [BoxShadow(color: primary.withValues(alpha: 0.3),
                      blurRadius: 20, offset: const Offset(0, 10))],
                  ),
                  child: Column(
                    children: [
                      const Text('صافي الأرباح',
                        style: TextStyle(fontFamily: 'Tajawal', color: Colors.white70, fontSize: 14)),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(totalProfits.toStringAsFixed(0),
                            style: const TextStyle(fontFamily: 'Tajawal', color: Colors.white,
                              fontSize: 40, fontWeight: FontWeight.bold)),
                          const Padding(
                            padding: EdgeInsets.only(bottom: 8, right: 6),
                            child: Text('د.ل',
                              style: TextStyle(fontFamily: 'Tajawal', color: Colors.white,
                                fontSize: 16, fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                Row(
                  children: [
                    Expanded(child: _statCard('إجمالي المبيعات', '${totalSales.toStringAsFixed(0)} د.ل', Colors.blue)),
                    const SizedBox(width: 12),
                    Expanded(child: _statCard('العمولة المدفوعة', '${totalCommission.toStringAsFixed(0)} د.ل', Colors.orange)),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: _statCard('طلبات مكتملة', '$completedOrders', Colors.green)),
                    const SizedBox(width: 12),
                    Expanded(child: _statCard('طلبات معلقة', '$pendingOrders', Colors.deepOrange)),
                  ],
                ),
                const SizedBox(height: 24),

                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.amber.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.amber.withValues(alpha: 0.4)),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.info_outline, color: Colors.orange, size: 22),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'تُحسب الأرباح تلقائياً من الطلبات المكتملة فقط، بعد خصم عمولة التطبيق.',
                          style: TextStyle(fontFamily: 'Tajawal', color: Colors.orange, fontSize: 12, height: 1.5),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [primary, primaryDark]),
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(Icons.trending_up_rounded, color: Colors.white, size: 22),
        ),
        const SizedBox(width: 12),
        const Text('الأرباح',
          style: TextStyle(fontFamily: 'Tajawal', color: textDark, fontSize: 22, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _statCard(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: color.withValues(alpha: 0.08),
          blurRadius: 12, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
            style: const TextStyle(fontFamily: 'Tajawal', color: textLight, fontSize: 11)),
          const SizedBox(height: 6),
          Text(value,
            style: TextStyle(fontFamily: 'Tajawal', color: color, fontSize: 16, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
