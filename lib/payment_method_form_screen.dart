import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'app_theme.dart';
import 'api_service.dart';
import 'providers.dart';

class PaymentMethodFormScreen extends StatefulWidget {
  final Map<String, dynamic>? method;
  const PaymentMethodFormScreen({super.key, this.method});

  @override
  State<PaymentMethodFormScreen> createState() => _PaymentMethodFormScreenState();
}

class _PaymentMethodFormScreenState extends State<PaymentMethodFormScreen> {
  final _nameCtrl = TextEditingController();
  final _numberCtrl = TextEditingController();
  String _type = 'wallet';
  bool _isDefault = false;
  bool _saving = false;
  final ApiService _api = ApiService();

  @override
  void initState() {
    super.initState();
    final m = widget.method;
    if (m != null) {
      _type = m['type']?.toString() ?? 'wallet';
      _nameCtrl.text = m['name']?.toString() ?? '';
      _numberCtrl.text = m['number']?.toString() ?? '';
      _isDefault = (m['is_default'] ?? false) == true;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _numberCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final token = context.read<AuthProvider>().token;
    if (token == null) return;
    if (_numberCtrl.text.trim().isEmpty) return;

    setState(() => _saving = true);
    final payload = {
      'type': _type,
      'name': _nameCtrl.text.trim().isEmpty ? null : _nameCtrl.text.trim(),
      'number': _numberCtrl.text.trim(),
      'is_default': _isDefault,
    };

    try {
      Map<String, dynamic> result;
      if (widget.method == null) {
        result = await _api.addPaymentMethod(token, payload);
      } else {
        result = await _api.updatePaymentMethod(token, widget.method!['id'].toString(), payload);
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
        title: Text(widget.method == null ? 'إضافة طريقة دفع' : 'تعديل طريقة الدفع'),
        backgroundColor: AppTheme.surface,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('النوع', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
            const SizedBox(height: 8),
            Row(
              children: [
                _typeChip('wallet', 'محفظة'),
                const SizedBox(width: 8),
                _typeChip('instapay', 'انستا باي'),
              ],
            ),
            const SizedBox(height: 16),
            const Text('الاسم', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
            const SizedBox(height: 6),
            TextField(controller: _nameCtrl, decoration: const InputDecoration(hintText: 'اسم المحفظة/انستا باي')),
            const SizedBox(height: 12),
            const Text('الرقم', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
            const SizedBox(height: 6),
            TextField(controller: _numberCtrl, decoration: const InputDecoration(hintText: 'رقم المحفظة أو انستا باي'), keyboardType: TextInputType.phone),
            const SizedBox(height: 12),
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
    );
  }

  Widget _typeChip(String value, String label) {
    final selected = _type == value;
    return GestureDetector(
      onTap: () => setState(() => _type = value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppTheme.primary : AppTheme.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? AppTheme.primary : AppTheme.divider),
        ),
        child: Text(label, style: TextStyle(color: selected ? Colors.white : AppTheme.textSecondary, fontWeight: FontWeight.w600)),
      ),
    );
  }
}
