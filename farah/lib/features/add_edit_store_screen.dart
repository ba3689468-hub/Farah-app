import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:farah/core/constants/app_colors.dart';

class AddEditStoreScreen extends StatefulWidget {
  final Map<String, dynamic>? storeData;
  final String? initialType; // ✅ تمت إضافة هذا المتغير هنا لحل المشكلة

  const AddEditStoreScreen({super.key, this.storeData, this.initialType});

  @override
  State<AddEditStoreScreen> createState() => _AddEditStoreScreenState();
}

class _AddEditStoreScreenState extends State<AddEditStoreScreen> {
  static const Color primary = AppColors.primary;
  static const Color textDark = AppColors.textPrimary;
  static const Color textLight = AppColors.textSecondary;

  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameCtrl;
  late TextEditingController _categoryCtrl;
  late TextEditingController _locationCtrl;
  late TextEditingController _logoCtrl;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.storeData?['name'] ?? '');
    
    // ✅ إذا تم تمرير initialType (من صفحة اختيار النوع)، يتم وضعه في حقل التصنيف تلقائياً
    _categoryCtrl = TextEditingController(text: widget.storeData?['category'] ?? widget.initialType ?? '');
    
    _locationCtrl = TextEditingController(text: widget.storeData?['city'] ?? '');
    _logoCtrl = TextEditingController(text: widget.storeData?['logo'] ?? '');
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _categoryCtrl.dispose();
    _locationCtrl.dispose();
    _logoCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveStore() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      final data = {
        'providerId': uid,
        'name': _nameCtrl.text.trim(),
        'category': _categoryCtrl.text.trim(),
        'city': _locationCtrl.text.trim(),
        'logo': _logoCtrl.text.trim(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

      if (widget.storeData == null) {
        data['createdAt'] = FieldValue.serverTimestamp();
        await FirebaseFirestore.instance.collection('stores').add(data);
      } else {
        await FirebaseFirestore.instance.collection('stores').doc(widget.storeData!['_id']).update(data);
      }

      if (mounted) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('✅ تم حفظ المتجر بنجاح', style: TextStyle(fontFamily: 'Tajawal')), backgroundColor: Colors.green));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('خطأ: $e', style: TextStyle(fontFamily: 'Tajawal')), backgroundColor: Colors.redAccent));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.storeData != null;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        title: Text(isEditing ? 'تعديل المتجر' : 'إضافة متجر جديد', style: const TextStyle(fontFamily: 'Tajawal', fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _buildTextField('اسم المتجر', _nameCtrl, Icons.storefront, (v) => v!.isEmpty ? 'مطلوب' : null),
              const SizedBox(height: 16),
              _buildTextField('التصنيف (مثال: فساتين، ضيافة)', _categoryCtrl, Icons.category, (v) => v!.isEmpty ? 'مطلوب' : null),
              const SizedBox(height: 16),
              _buildTextField('المدينة والمنطقة', _locationCtrl, Icons.location_on, (v) => v!.isEmpty ? 'مطلوب' : null),
              const SizedBox(height: 16),
              _buildTextField('رابط الشعار (URL)', _logoCtrl, Icons.image, null),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity, height: 54,
                child: ElevatedButton(
                  onPressed: _loading ? null : _saveStore,
                  style: ElevatedButton.styleFrom(backgroundColor: primary, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                  child: _loading ? const CircularProgressIndicator(color: Colors.white) : Text(isEditing ? 'حفظ التعديلات' : 'إضافة المتجر', style: const TextStyle(fontFamily: 'Tajawal', fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController ctrl, IconData icon, String? Function(String?)? validator) {
    return TextFormField(
      controller: ctrl,
      validator: validator,
      style: const TextStyle(fontFamily: 'Tajawal', color: textDark),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(fontFamily: 'Tajawal', color: textLight),
        prefixIcon: Icon(icon, color: primary),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Colors.grey.shade200)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: primary, width: 1.5)),
      ),
    );
  }
}
