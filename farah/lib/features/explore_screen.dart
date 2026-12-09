import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:farah/core/constants/app_colors.dart';
import '../hall_details_screen.dart'; 
import '../core/widgets/shimmer_loading.dart'; 
import 'package:farah/features/store_details_screen.dart'; 

class ExploreScreen extends StatefulWidget {
  final String initialFilter; 
  const ExploreScreen({super.key, this.initialFilter = 'الكل'});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  static const Color primary = AppColors.primary;
  static const Color primaryDark = AppColors.primaryDark;
  static const Color textDark = AppColors.textPrimary;
  static const Color textLight = AppColors.textSecondary;
  static const Color rubyRed = Color(0xFFC2185B);

  String _selectedCategory = 'الكل';
  final List<String> _categories = ['الكل', 'قاعات أفراح', 'متاجر', 'فساتين', 'تجميل', 'ضيافة'];

  late Future<List<Map<String, dynamic>>> _exploreDataFuture;

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.initialFilter == 'قاعات' ? 'قاعات أفراح' : (widget.initialFilter == 'متاجر' ? 'متاجر' : 'الكل');
    _fetchData();
  }

  void _fetchData() {
    setState(() {
      _exploreDataFuture = _getMixedData();
    });
  }

  Future<List<Map<String, dynamic>>> _getMixedData() async {
    List<Map<String, dynamic>> mixedList = [];
    try {
      // جلب القاعات
      final hallsSnapshot = await FirebaseFirestore.instance.collection('halls').get();
      for (var doc in hallsSnapshot.docs) {
        var data = doc.data();
        data['_id'] = doc.id;
        data['_type'] = 'hall'; 
        mixedList.add(data);
      }
      
      // جلب المتاجر
      final storesSnapshot = await FirebaseFirestore.instance.collection('stores').get(); 
      for (var doc in storesSnapshot.docs) {
        var data = doc.data();
        data['_id'] = doc.id;
        data['_type'] = 'store'; 
        mixedList.add(data);
      }
      return mixedList;
    } catch (e) {
      throw Exception('حدث خطأ في جلب البيانات: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ));

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA), // خلفية رمادية فاتحة جداً لتبدأ البطاقات البيضاء بالظهور
      body: Column(
        children: [
          _buildRubyHeader(),
          _buildCategoryChips(),
          
          Expanded(
            child: FutureBuilder<List<Map<String, dynamic>>>(
              future: _exploreDataFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const ShimmerLoading(); 
                }
                if (snapshot.hasError) {
                  return Center(child: Text('${snapshot.error}', style: const TextStyle(fontFamily: 'Tajawal')));
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text('لا توجد بيانات', style: TextStyle(fontFamily: 'Tajawal')));
                }

                List<Map<String, dynamic>> displayData = snapshot.data!;
                
                // فلترة البيانات بناءً على التصنيف المختار
                if (_selectedCategory == 'قاعات أفراح') {
                  displayData = displayData.where((item) => item['_type'] == 'hall').toList();
                } else if (_selectedCategory == 'متاجر') {
                  displayData = displayData.where((item) => item['_type'] == 'store').toList();
                } else if (_selectedCategory != 'الكل') {
                  // فلترة حسب تصنيف المتجر (إذا كان موجوداً في قاعدة البيانات)
                  displayData = displayData.where((item) => item['category'] == _selectedCategory).toList();
                }

                // تقسيم البيانات لأقسام
                final halls = displayData.where((item) => item['_type'] == 'hall').toList();
                final stores = displayData.where((item) => item['_type'] == 'store').toList();

                return ListView(
                  padding: const EdgeInsets.only(bottom: 100),
                  children: [
                    if (halls.isNotEmpty) 
                      _buildSection('قاعات أفراح مميزة', halls, isHall: true),
                    
                    if (stores.isNotEmpty) 
                      _buildSection('متاجر وخدمات', stores, isHall: false),
                      
                    if (halls.isEmpty && stores.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(40),
                        child: Center(child: Text('لا يوجد شيء في هذا القسم', style: TextStyle(fontFamily: 'Tajawal'))),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // ✅ الهيدر القرمزي
  Widget _buildRubyHeader() {
    final top = MediaQuery.of(context).padding.top;
    return Container(
      padding: EdgeInsets.only(top: top + 12, bottom: 20),
      decoration: const BoxDecoration(
        color: rubyRed,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                _headerButton(icon: Icons.arrow_forward_ios_rounded, onTap: () => Navigator.pop(context)),
                const Spacer(),
                const Text('استكشاف', style: TextStyle(fontFamily: 'Tajawal', color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900)),
                const Spacer(),
                const SizedBox(width: 42), 
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 20),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Row(
              children: [
                Icon(Icons.search, color: rubyRed),
                SizedBox(width: 10),
                Text('ابحث عن قاعة أو متجر...', style: TextStyle(fontFamily: 'Tajawal', color: Colors.grey, fontSize: 14)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _headerButton({required IconData icon, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 42, height: 42,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
        ),
        child: Icon(icon, color: Colors.white, size: 18),
      ),
    );
  }

  // ✅ شريط التصنيفات الأفقي (Chips)
  Widget _buildCategoryChips() {
    return Container(
      height: 60,
      margin: const EdgeInsets.only(top: 10),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: _categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, i) {
          final isSelected = _selectedCategory == _categories[i];
          return GestureDetector(
            onTap: () => setState(() => _selectedCategory = _categories[i]),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isSelected ? rubyRed : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: isSelected ? rubyRed : Colors.grey.shade300),
                boxShadow: isSelected ? [BoxShadow(color: rubyRed.withValues(alpha: 0.3), blurRadius: 8, offset: const Offset(0, 4))] : [],
              ),
              child: Text(
                _categories[i],
                style: TextStyle(
                  fontFamily: 'Tajawal',
                  color: isSelected ? Colors.white : textDark,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // ✅ قسم عرض القائمة الأفقية (مستوحى من الصورة)
  Widget _buildSection(String title, List<Map<String, dynamic>> items, {required bool isHall}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(fontFamily: 'Tajawal', color: textDark, fontSize: 18, fontWeight: FontWeight.bold),
              ),
              GestureDetector(
                onTap: () {
                  // هنا يمكنك إضافة كود للانتقال لصفحة تعرض كل عناصر هذا القسم
                },
                child: Row(
                  children: [
                    const Icon(Icons.arrow_back, color: rubyRed, size: 16), // سهم صغير يشير لليسار
                    const SizedBox(width: 4),
                    Text('عرض الكل', style: TextStyle(fontFamily: 'Tajawal', color: rubyRed, fontSize: 13, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 230, // ارتفاع البطاقة
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(width: 16),
            itemBuilder: (context, i) {
              return _buildCard(items[i], isHall: isHall);
            },
          ),
        ),
      ],
    );
  }

  // ✅ تصميم البطاقة (مستوحى من الصورة ولكن بلمسة "فرح")
  Widget _buildCard(Map<String, dynamic> item, {required bool isHall}) {
    final name = item['name'] ?? (isHall ? 'قاعة' : 'متجر');
    final city = item['city'] ?? item['location'] ?? 'غير محدد'; 
    final image = item['image'] ?? item['coverImage'];

    return GestureDetector(
      onTap: () {
        if (isHall) {
          Navigator.push(context, MaterialPageRoute(builder: (_) => HallDetailsScreen(hallData: item)));
        } else {
          Navigator.push(context, MaterialPageRoute(builder: (_) => StoreDetailsScreen(storeId: item['_id'], storeData: item)));
        }
      },
      child: SizedBox(
        width: 160, // عرض البطاقة
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // الصورة
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: SizedBox(
                height: 160,
                width: double.infinity,
                child: (image != null && image.toString().isNotEmpty)
                    ? CachedNetworkImage(
                        imageUrl: image.toString(), 
                        fit: BoxFit.cover, 
                        placeholder: (context, url) => Container(color: Colors.grey[200]),
                        errorWidget: (context, url, error) => Container(color: primary.withValues(alpha: 0.1), child: Icon(Icons.broken_image, color: primary)),
                      )
                    : Container(
                        color: primary.withValues(alpha: 0.1), 
                        child: Icon(isHall ? Icons.celebration : Icons.store, color: primary, size: 40)
                      ),
              ),
            ),
            const SizedBox(height: 10),
            // الاسم
            Text(
              name, 
              style: const TextStyle(fontFamily: 'Tajawal', color: textDark, fontSize: 15, fontWeight: FontWeight.bold), 
              maxLines: 1, 
              overflow: TextOverflow.ellipsis
            ),
            const SizedBox(height: 4),
            // الموقع
            Row(
              children: [
                const Icon(Icons.location_on_outlined, color: textLight, size: 14),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    city, 
                    style: const TextStyle(fontFamily: 'Tajawal', color: textLight, fontSize: 12), 
                    maxLines: 1, 
                    overflow: TextOverflow.ellipsis
                  )
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
