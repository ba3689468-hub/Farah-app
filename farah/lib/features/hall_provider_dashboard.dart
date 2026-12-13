import 'dart:async';
import 'dart:ui' as ui;
import 'package:farah/core/constants/app_colors.dart';
import 'package:farah/core/utils/notification_helper.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'add_edit_hall_screen.dart';
import 'add_manual_booking_screen.dart';
import 'api_integration_screen.dart';
import 'edit_profile_screen.dart';
import 'notifications_screen.dart';
import 'auth/presentation/screens/login_screen_farah.dart';

class HallProviderDashboardScreen extends StatefulWidget {
  const HallProviderDashboardScreen({super.key});
  @override
  State<HallProviderDashboardScreen> createState() => _HallProviderDashboardScreenState();
}

class _HallProviderDashboardScreenState extends State<HallProviderDashboardScreen> {
  static const Color primary = AppColors.primary;
  static const Color primaryDark = AppColors.primaryDark;
  static const Color textDark = AppColors.textPrimary;
  static const Color textLight = AppColors.textSecondary;

  late Future<Map<String, dynamic>> _dataFuture;
  String _filter = 'all';
  int _currentTab = 0;
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _loadData();
    _ticker = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  void _loadData() {
    setState(() {
      _dataFuture = _fetchProviderData();
    });
  }

  Future<Map<String, dynamic>> _fetchProviderData() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) throw 'يجب تسجيل الدخول';

    List<QueryDocumentSnapshot<Map<String, dynamic>>> halls = [];
    for (final field in ['providerId', 'ownerId', 'userId']) {
      final snap = await FirebaseFirestore.instance.collection('halls').where(field, isEqualTo: uid).get();
      if (snap.docs.isNotEmpty) {
        halls = snap.docs;
        break;
      }
    }

    final List<QueryDocumentSnapshot<Map<String, dynamic>>> allBookings = [];
    if (halls.isNotEmpty) {
      final hallIds = halls.map((d) => d.id).toList();
      for (int i = 0; i < hallIds.length; i += 10) {
        final end = (i + 10 > hallIds.length) ? hallIds.length : i + 10;
        final chunk = hallIds.sublist(i, end);
        final snap = await FirebaseFirestore.instance.collection('bookings').where('hallId', whereIn: chunk).get();
        allBookings.addAll(snap.docs);
      }
    }

    final userIds = <String>{};
    for (final b in allBookings) {
      final u = (b.data()['userId'] ?? '') as String;
      if (u.isNotEmpty && !u.startsWith('manual_') && !u.startsWith('external_')) userIds.add(u);
    }
    
    final Map<String, String> userMap = {};
    for (final u in userIds) {
      final doc = await FirebaseFirestore.instance.collection('users').doc(u).get();
      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>?;
        userMap[u] = data?['fullName'] ?? 'زبون';
      }
    }

    allBookings.sort((a, b) {
      final aT = a.data()['createdAt'] as Timestamp?;
      final bT = b.data()['createdAt'] as Timestamp?;
      if (aT == null && bT == null) return 0;
      if (aT == null) return 1;
      if (bT == null) return -1;
      return bT.compareTo(aT);
    });

    return {'halls': halls, 'bookings': allBookings, 'userMap': userMap};
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: IndexedStack(
          index: _currentTab,
          children: [
            _buildDashboardTab(),
            _buildMyHallsTab(),
            _buildBookingsTab(),
            const HallProviderProfileTab(),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildDashboardTab() {
    return FutureBuilder<Map<String, dynamic>>(
      future: _dataFuture,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator(color: primary));
        if (snap.hasError) return _buildError(snap.error.toString());

        final data = snap.data!;
        final bookings = data['bookings'] as List<QueryDocumentSnapshot<Map<String, dynamic>>>;

        return CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _buildAppBar('لوحة المزود')),
            SliverToBoxAdapter(child: _buildStats(bookings)),
            SliverToBoxAdapter(child: _buildQuickActions()),
            const SliverToBoxAdapter(child: SizedBox(height: 30)),
          ],
        );
      },
    );
  }

  Widget _buildQuickActions() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () async {
                final result = await Navigator.push(context, MaterialPageRoute(builder: (_) => const AddManualBookingScreen()));
                if (result == true) _loadData();
              },
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.blue.withValues(alpha: 0.2))),
                child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.bookmark_add_outlined, color: Colors.blue, size: 20), SizedBox(width: 8), Text('حجز يدوي', style: TextStyle(fontFamily: 'Tajawal', color: textDark, fontSize: 13, fontWeight: FontWeight.bold))]),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: GestureDetector(
              onTap: () async => await Navigator.push(context, MaterialPageRoute(builder: (_) => const ApiIntegrationScreen())),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.purple.withValues(alpha: 0.2))),
                child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.api, color: Colors.purple, size: 20), SizedBox(width: 8), Text('ربط API', style: TextStyle(fontFamily: 'Tajawal', color: textDark, fontSize: 13, fontWeight: FontWeight.bold))]),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMyHallsTab() {
    return FutureBuilder<Map<String, dynamic>>(
      future: _dataFuture,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator(color: primary));
        if (snap.hasError) return _buildError(snap.error.toString());

        final data = snap.data!;
        final halls = data['halls'] as List<QueryDocumentSnapshot<Map<String, dynamic>>>;

        return CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _buildAppBar('قاعاتي')),
            if (halls.isEmpty)
              SliverFillRemaining(child: _buildNoHalls())
            else
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, i) => Padding(padding: const EdgeInsets.only(bottom: 16), child: _buildHallFullCard(halls[i].data(), halls[i].id)),
                    childCount: halls.length,
                  ),
                ),
              ),
            const SliverToBoxAdapter(child: SizedBox(height: 30)),
          ],
        );
      },
    );
  }

  Widget _buildBookingsTab() {
    return FutureBuilder<Map<String, dynamic>>(
      future: _dataFuture,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator(color: primary));
        if (snap.hasError) return _buildError(snap.error.toString());

        final data = snap.data!;
        final bookings = data['bookings'] as List<QueryDocumentSnapshot<Map<String, dynamic>>>;
        final userMap = data['userMap'] as Map<String, String>;

        final filtered = _filter == 'all' ? bookings : bookings.where((b) => (b.data() as Map)['status'] == _filter).toList();

        return CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _buildAppBar('الحجوزات')),
            if (filtered.isEmpty)
              SliverFillRemaining(child: _buildEmptyBookings())
            else
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, i) => Padding(padding: const EdgeInsets.only(bottom: 14), child: _buildBookingCard(filtered[i].data(), filtered[i].id, userMap)),
                    childCount: filtered.length,
                  ),
                ),
              ),
            const SliverToBoxAdapter(child: SizedBox(height: 30)),
          ],
        );
      },
    );
  }

  Widget _buildAppBar(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Row(
        children: [
          Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(gradient: const LinearGradient(colors: [primary, primaryDark]), borderRadius: BorderRadius.circular(14)), child: const Icon(Icons.storefront, color: Colors.white, size: 22)),
          const SizedBox(width: 12),
          Text(title, style: const TextStyle(fontFamily: 'Tajawal', color: textDark, fontSize: 22, fontWeight: FontWeight.bold)),
          const Spacer(),
          if (_currentTab == 0 || _currentTab == 1) ...[
            GestureDetector(
              onTap: () async {
                final result = await Navigator.push(context, MaterialPageRoute(builder: (_) => const AddEditHallScreen()));
                if (result == true) _loadData();
              },
              child: Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: primary.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(14)), child: const Icon(Icons.add, color: primary, size: 22)),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBottomNav() {
    final items = [
      {'icon': Icons.dashboard_outlined, 'active': Icons.dashboard, 'label': 'الرئيسية'},
      {'icon': Icons.storefront_outlined, 'active': Icons.storefront, 'label': 'قاعاتي'},
      {'icon': Icons.event_note_outlined, 'active': Icons.event_note, 'label': 'الحجوزات'},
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
              padding: EdgeInsets.symmetric(horizontal: active ? 12 : 8, vertical: 8),
              decoration: BoxDecoration(gradient: active ? const LinearGradient(colors: [primary, primaryDark]) : null, borderRadius: BorderRadius.circular(20)),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(active ? items[i]['active'] as IconData : items[i]['icon'] as IconData, color: active ? Colors.white : textLight, size: 20),
                  if (active) ...[
                    const SizedBox(width: 5),
                    Text(items[i]['label'] as String, style: const TextStyle(fontFamily: 'Tajawal', color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                  ],
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildStats(List<QueryDocumentSnapshot<Map<String, dynamic>>> bookings) {
    int pending = 0, waiting = 0, confirmed = 0, netProfit = 0;
    for (final b in bookings) {
      final data = b.data();
      final status = data['status'] ?? 'pending';
      if (status == 'pending') pending++;
      if (status == 'pending_attendance') waiting++;
      if (status == 'confirmed' || status == 'completed') {
        confirmed++;
        netProfit += (data['providerNet'] ?? 0) as int;
      }
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Column(
        children: [
          Row(children: [_statCard(Icons.access_time, 'انتظار', '$pending', Colors.orange), const SizedBox(width: 10), _statCard(Icons.event_available, 'حضور', '$waiting', Colors.deepOrange)]),
          const SizedBox(height: 10),
          Row(children: [_statCard(Icons.check_circle, 'مؤكدة', '$confirmed', Colors.green), const SizedBox(width: 10), _statCard(Icons.payments, 'الأرباح', '$netProfit', primary)]),
        ],
      ),
    );
  }

  Widget _statCard(IconData icon, String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: color.withValues(alpha: 0.08), blurRadius: 15, offset: const Offset(0, 5))]),
        child: Column(children: [Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: color.withValues(alpha: 0.12), shape: BoxShape.circle), child: Icon(icon, color: color, size: 18)), const SizedBox(height: 8), Text(value, style: const TextStyle(fontFamily: 'Tajawal', color: textDark, fontSize: 16, fontWeight: FontWeight.bold)), const SizedBox(height: 2), Text(label, style: const TextStyle(fontFamily: 'Tajawal', color: textLight, fontSize: 11))]),
      ),
    );
  }

  Widget _buildHallFullCard(Map<String, dynamic> hall, String hallId) {
    final name = hall['name'] ?? 'قاعة';
    final image = hall['image'] ?? hall['coverImage'];
    final price = hall['price'] ?? 0;

    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: primary.withValues(alpha: 0.06), blurRadius: 15, offset: const Offset(0, 5))]),
      child: Column(
        children: [
          Row(
            children: [
              ClipRRect(borderRadius: const BorderRadius.horizontal(right: Radius.circular(20)), child: SizedBox(width: 100, height: 100, child: (image != null && image.toString().isNotEmpty) ? Image.network(image.toString(), fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(color: primary.withValues(alpha: 0.1), child: const Icon(Icons.celebration, color: primary))) : Container(color: primary.withValues(alpha: 0.1), child: const Icon(Icons.celebration, color: primary)))),
              const SizedBox(width: 16),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(name, style: const TextStyle(fontFamily: 'Tajawal', color: textDark, fontSize: 16, fontWeight: FontWeight.bold)), const SizedBox(height: 6), Text('$price د.ل', style: const TextStyle(fontFamily: 'Tajawal', color: primary, fontSize: 14, fontWeight: FontWeight.bold))])),
              IconButton(icon: const Icon(Icons.edit, color: Colors.grey), onPressed: () async { await Navigator.push(context, MaterialPageRoute(builder: (_) => AddEditHallScreen(hallData: hall, hallId: hallId))); _loadData(); }),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildBookingCard(Map<String, dynamic> data, String docId, Map<String, String> userMap) {
    final hallName = data['hallName'] ?? 'قاعة';
    final customerName = userMap[data['userId']] ?? 'زبون';
    final status = data['status'] ?? 'pending';
    Color statusColor = status == 'confirmed' ? Colors.green : (status == 'cancelled' ? Colors.red : Colors.orange);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: statusColor.withValues(alpha: 0.3))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(hallName, style: const TextStyle(fontFamily: 'Tajawal', fontWeight: FontWeight.bold)), Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: statusColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)), child: Text(status, style: TextStyle(fontFamily: 'Tajawal', color: statusColor, fontSize: 10)))]),
          const SizedBox(height: 8),
          Text('العميل: $customerName', style: const TextStyle(fontFamily: 'Tajawal', color: textLight, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildNoHalls() => const Center(child: Text('لا توجد قاعات', style: TextStyle(fontFamily: 'Tajawal')));
  Widget _buildEmptyBookings() => const Center(child: Text('لا توجد حجوزات', style: TextStyle(fontFamily: 'Tajawal')));
  Widget _buildError(String msg) => Center(child: Text(msg, style: const TextStyle(fontFamily: 'Tajawal', color: Colors.red)));
}

// شاشة حسابي للقاعات
class HallProviderProfileTab extends StatefulWidget {
  const HallProviderProfileTab({super.key});
  @override
  State<HallProviderProfileTab> createState() => _HallProviderProfileTabState();
}

class _HallProviderProfileTabState extends State<HallProviderProfileTab> {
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
              Container(width: 90, height: 90, decoration: const BoxDecoration(shape: BoxShape.circle, gradient: LinearGradient(colors: [primary, primaryDark])), child: const Icon(Icons.person, size: 45, color: Colors.white)),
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
