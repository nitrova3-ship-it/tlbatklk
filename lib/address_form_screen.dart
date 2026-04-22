import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'app_theme.dart';
import 'api_service.dart';
import 'providers.dart';

class AddressFormScreen extends StatefulWidget {
  final Map<String, dynamic>? address;
  const AddressFormScreen({super.key, this.address});

  @override
  State<AddressFormScreen> createState() => _AddressFormScreenState();
}

class _AddressFormScreenState extends State<AddressFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _labelCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _landmarkCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _phoneAltCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  bool _isDefault = false;
  bool _saving = false;

  final ApiService _api = ApiService();

  @override
  void initState() {
    super.initState();
    final a = widget.address;
    if (a != null) {
      _labelCtrl.text = a['label']?.toString() ?? '';
      _addressCtrl.text = a['address']?.toString() ?? '';
      _landmarkCtrl.text = a['landmark']?.toString() ?? '';
      _phoneCtrl.text = a['phone']?.toString() ?? '';
      _phoneAltCtrl.text = a['phone_alt']?.toString() ?? '';
      _noteCtrl.text = a['note']?.toString() ?? '';
      _isDefault = (a['is_default'] ?? false) == true;
    }
  }

  @override
  void dispose() {
    _labelCtrl.dispose();
    _addressCtrl.dispose();
    _landmarkCtrl.dispose();
    _phoneCtrl.dispose();
    _phoneAltCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final token = context.read<AuthProvider>().token;
    if (token == null) return;

    setState(() => _saving = true);
    final payload = {
      'label': _labelCtrl.text.trim().isEmpty ? null : _labelCtrl.text.trim(),
      'address': _addressCtrl.text.trim(),
      'landmark': _landmarkCtrl.text.trim().isEmpty ? null : _landmarkCtrl.text.trim(),
      'phone': _phoneCtrl.text.trim().isEmpty ? null : _phoneCtrl.text.trim(),
      'phone_alt': _phoneAltCtrl.text.trim().isEmpty ? null : _phoneAltCtrl.text.trim(),
      'note': _noteCtrl.text.trim().isEmpty ? null : _noteCtrl.text.trim(),
      'is_default': _isDefault,
    };

    try {
      Map<String, dynamic> result;
      if (widget.address == null) {
        result = await _api.addAddress(token, payload);
      } else {
        result = await _api.updateAddress(token, widget.address!['id'].toString(), payload);
      }
      if (!mounted) return;
      Navigator.pop(context, result['data'] ?? payload);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: Text(widget.address == null ? 'إضافة عنوان' : 'تعديل العنوان'),
        backgroundColor: AppTheme.surface,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _field(label: 'اسم العنوان', controller: _labelCtrl, hint: 'مثلاً: المنزل'),
              _field(label: 'العنوان', controller: _addressCtrl, hint: 'الشارع والعمارة والشقة', required: true),
              _field(label: 'أقرب علامة مميزة', controller: _landmarkCtrl, hint: 'مثلاً: بجوار بنك كذا'),
              _field(label: 'رقم الموبايل', controller: _phoneCtrl, hint: '01xxxxxxxxx', keyboard: TextInputType.phone),
              _field(label: 'رقم احتياطي (اختياري)', controller: _phoneAltCtrl, hint: '01xxxxxxxxx', keyboard: TextInputType.phone),
              _field(label: 'ملاحظة', controller: _noteCtrl, hint: 'أي تفاصيل إضافية', maxLines: 2),
              Row(
                children: [
                  Checkbox(value: _isDefault, onChanged: (v) => setState(() => _isDefault = v ?? false)),
                  const Text('اجعله افتراضي'),
                ],
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Text('حفظ'),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _field({
    required String label,
    required TextEditingController controller,
    required String hint,
    bool required = false,
    TextInputType? keyboard,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          keyboardType: keyboard,
          maxLines: maxLines,
          decoration: InputDecoration(hintText: hint),
          validator: required ? (v) => (v == null || v.isEmpty) ? 'هذا الحقل مطلوب' : null : null,
        ),
        const SizedBox(height: 12),
      ],
    );
  }
}
