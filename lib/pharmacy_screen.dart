import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'app_theme.dart';
import 'providers.dart';
import 'login_screen.dart';
import 'api_service.dart';
import 'addresses_screen.dart';
import 'address_form_screen.dart';
import 'payment_methods_screen.dart';
import 'payment_method_form_screen.dart';

class PharmacyScreen extends StatefulWidget {
  const PharmacyScreen({super.key});

  @override
  State<PharmacyScreen> createState() => _PharmacyScreenState();
}

class _PharmacyScreenState extends State<PharmacyScreen> {
  bool _prescriptionUploaded = false;
  bool _uploading = false;
  String? _uploadedFileName;
  File? _prescriptionFile;
  bool _orderPlaced = false;
  final ApiService _api = ApiService();
  final TextEditingController _notesCtrl = TextEditingController();
  Map<String, dynamic>? _selectedAddress;
  String _selectedPayment = 'cash';
  Map<String, dynamic>? _selectedPaymentMethod;

  final List<Map<String, String>> _tips = [
    {'emoji': '📸', 'title': 'صور الروشتة', 'desc': 'خد صورة واضحة للروشتة كاملة'},
    {'emoji': '🔍', 'title': 'تأكد من الوضوح', 'desc': 'لازم يتقرأ اسم الدكتور والأدوية'},
    {'emoji': '⚡', 'title': 'توصيل سريع', 'desc': 'بنوصل خلال 45-60 دقيقة'},
    {'emoji': '💊', 'title': 'كل الأدوية', 'desc': 'بنجيب جميع الأدوية المتاحة'},
  ];

  @override
  void dispose() {
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _uploadPrescription(String source) async {
    try {
      setState(() => _uploading = true);
      File? file;
      if (source == 'camera' || source == 'gallery') {
        final picker = ImagePicker();
        final picked = await picker.pickImage(
          source: source == 'camera' ? ImageSource.camera : ImageSource.gallery,
          imageQuality: 80,
        );
        if (picked != null) file = File(picked.path);
      } else if (source == 'pdf') {
        final result = await FilePicker.platform.pickFiles(
          type: FileType.custom,
          allowedExtensions: ['pdf'],
        );
        if (result != null && result.files.single.path != null) {
          file = File(result.files.single.path!);
        }
      }

      if (file == null) {
        setState(() => _uploading = false);
        return;
      }
      final pickedFile = file;

      setState(() {
        _uploading = false;
        _prescriptionUploaded = true;
        _prescriptionFile = pickedFile;
        _uploadedFileName = pickedFile.path.split('/').last;
      });
    } finally {
      if (mounted) Navigator.pop(context);
    }
  }

  Future<void> _placeOrder() async {
    final auth = context.read<AuthProvider>();
    final token = auth.token;
    if (token == null) return;

    if (_selectedAddress == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('اختر عنوان التوصيل'), backgroundColor: AppTheme.error),
      );
      return;
    }
    if (_selectedPayment == 'wallet' && _selectedPaymentMethod == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('اختر طريقة دفع (محفظة/انستا باي)'), backgroundColor: AppTheme.error),
      );
      return;
    }

    setState(() => _uploading = true);
    try {
      await _api.createPharmacyOrder(
        token: token,
        customerName: auth.currentUser?.name ?? 'عميل',
        phone: auth.currentUser?.phone ?? '',
        address: _selectedAddress?['address'],
        addressLabel: _selectedAddress?['label'],
        addressLandmark: _selectedAddress?['landmark'],
        addressPhone: _selectedAddress?['phone'],
        addressPhoneAlt: _selectedAddress?['phone_alt'],
        addressNote: _selectedAddress?['note'],
        paymentType: _selectedPayment == 'wallet' ? (_selectedPaymentMethod?['type'] ?? 'wallet') : 'cash',
        paymentName: _selectedPaymentMethod?['name'],
        paymentNumber: _selectedPaymentMethod?['number'],
        notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
        prescriptionImage: _prescriptionFile,
      );
      if (!mounted) return;
      setState(() {
        _uploading = false;
        _orderPlaced = true;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _uploading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('حصل خطأ أثناء إرسال الطلب، حاول تاني')),
      );
    }
  }

  void _showUploadOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('رفع الروشتة',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            const Text('اختار طريقة رفع الروشتة',
                style: TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
            const SizedBox(height: 20),
            _UploadOption(
              emoji: '📷',
              title: 'التقاط صورة',
              subtitle: 'صور الروشتة بالكاميرا دلوقتي',
              color: AppTheme.primary,
              onTap: () => _uploadPrescription('camera'),
            ),
            const SizedBox(height: 12),
            _UploadOption(
              emoji: '🖼️',
              title: 'من معرض الصور',
              subtitle: 'اختار صورة روشتة محفوظة',
              color: AppTheme.purple,
              onTap: () => _uploadPrescription('gallery'),
            ),
            const SizedBox(height: 12),
            _UploadOption(
              emoji: '📄',
              title: 'ملف PDF',
              subtitle: 'ارفع ملف روشتة PDF',
              color: AppTheme.success,
              onTap: () => _uploadPrescription('pdf'),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    if (_orderPlaced) return _OrderPlacedView();

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('الصيدلية'),
        backgroundColor: AppTheme.surface,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF00B894), Color(0xFF00CEC9)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text('💊', style: TextStyle(fontSize: 40)),
                  SizedBox(height: 12),
                  Text(
                    'توصيل الأدوية\nعلى باب بيتك',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        height: 1.3),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'ارفع الروشتة وهنجيبلك الأدوية خلال ساعة',
                    style: TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Tips
            const Text('إزاي بتشتغل؟',
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary)),
            const SizedBox(height: 14),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.4,
              ),
              itemCount: _tips.length,
              itemBuilder: (context, i) {
                final tip = _tips[i];
                return Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8)
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(tip['emoji']!,
                          style: const TextStyle(fontSize: 24)),
                      const SizedBox(height: 6),
                      Text(tip['title']!,
                          style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textPrimary)),
                      const SizedBox(height: 2),
                      Text(tip['desc']!,
                          style: const TextStyle(
                              fontSize: 11, color: AppTheme.textSecondary),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 28),

            // Upload section
            const Text('الروشتة الطبية',
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary)),
            const SizedBox(height: 14),

            if (!_prescriptionUploaded)
              // Upload box
              GestureDetector(
                onTap: _showUploadOptions,
                child: Container(
                  width: double.infinity,
                  height: 160,
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                        color: AppTheme.success.withOpacity(0.4),
                        width: 2,
                        style: BorderStyle.solid),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppTheme.success.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.upload_rounded,
                            size: 34, color: AppTheme.success),
                      ),
                      const SizedBox(height: 12),
                      const Text('اضغط لرفع الروشتة',
                          style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textPrimary)),
                      const SizedBox(height: 4),
                      const Text('صورة أو PDF مقبول',
                          style: TextStyle(
                              fontSize: 12, color: AppTheme.textSecondary)),
                    ],
                  ),
                ),
              )
            else
              // Uploaded state
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.success.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.success.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppTheme.success.withOpacity(0.15),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.check_circle_rounded,
                          color: AppTheme.success, size: 28),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('✅ تم رفع الروشتة بنجاح!',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.success,
                                  fontSize: 15)),
                          const SizedBox(height: 2),
                          Text(_uploadedFileName ?? '',
                              style: const TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.textSecondary)),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () =>
                          setState(() => _prescriptionUploaded = false),
                      child: const Text('تغيير',
                          style: TextStyle(color: AppTheme.primary)),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 16),

            // Note field
            if (_prescriptionUploaded)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('ملاحظات (اختياري)',
                      style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textPrimary)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _notesCtrl,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      hintText: 'مثلاً: عايز البديل لو الدواء مش متاح...',
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),

            // Address & payment
            if (_prescriptionUploaded) ...[
              const Text('عنوان التوصيل',
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary)),
              const SizedBox(height: 10),
              if (_selectedAddress != null)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.divider),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_selectedAddress!['label']?.toString().isNotEmpty == true ? _selectedAddress!['label'].toString() : 'عنوان',
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text(_selectedAddress!['address']?.toString() ?? ''),
                      if ((_selectedAddress!['landmark'] ?? '').toString().isNotEmpty)
                        Text('أقرب علامة: ${_selectedAddress!['landmark']}'),
                    ],
                  ),
                )
              else
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.divider),
                  ),
                  child: const Text('لم يتم اختيار عنوان بعد'),
                ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final res = await Navigator.push(context, MaterialPageRoute(builder: (_) => const AddressesScreen(selectMode: true)));
                        if (res != null) setState(() => _selectedAddress = res as Map<String, dynamic>);
                      },
                      icon: const Icon(Icons.location_on_outlined),
                      label: const Text('اختيار من العناوين'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        final res = await Navigator.push(context, MaterialPageRoute(builder: (_) => const AddressFormScreen()));
                        if (res != null) setState(() => _selectedAddress = res as Map<String, dynamic>);
                      },
                      icon: const Icon(Icons.add),
                      label: const Text('إضافة عنوان'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              const Text('طريقة الدفع',
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary)),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: ChoiceChip(
                      label: const Text('نقداً'),
                      selected: _selectedPayment == 'cash',
                      onSelected: (_) => setState(() => _selectedPayment = 'cash'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ChoiceChip(
                      label: const Text('محفظة/انستا باي'),
                      selected: _selectedPayment == 'wallet',
                      onSelected: (_) => setState(() => _selectedPayment = 'wallet'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (_selectedPayment == 'wallet')
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final res = await Navigator.push(context, MaterialPageRoute(builder: (_) => const PaymentMethodsScreen(selectMode: true)));
                          if (res != null) setState(() => _selectedPaymentMethod = res as Map<String, dynamic>);
                        },
                        icon: const Icon(Icons.credit_card),
                        label: const Text('اختيار طريقة دفع'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () async {
                          final res = await Navigator.push(context, MaterialPageRoute(builder: (_) => const PaymentMethodFormScreen()));
                          if (res != null) setState(() => _selectedPaymentMethod = res as Map<String, dynamic>);
                        },
                        icon: const Icon(Icons.add),
                        label: const Text('إضافة طريقة دفع'),
                      ),
                    ),
                  ],
                ),
              const SizedBox(height: 20),
            ],

            // Login warning
            if (!auth.isLoggedIn)
              Container(
                padding: const EdgeInsets.all(14),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: AppTheme.error.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.error.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.warning_amber_rounded,
                        color: AppTheme.error),
                    const SizedBox(width: 10),
                    Expanded(
                      child: const Text(
                          'لازم تسجل دخول عشان تكمل الطلب',
                          style:
                              TextStyle(color: AppTheme.error, fontSize: 13)),
                    ),
                    TextButton(
                      onPressed: () => Navigator.push(context,
                          MaterialPageRoute(builder: (_) => const LoginScreen())),
                      child: const Text('دخول'),
                    ),
                  ],
                ),
              ),

            // Submit button
            ElevatedButton(
              onPressed: !_prescriptionUploaded
                  ? null
                  : !auth.isLoggedIn
                      ? () => Navigator.push(context,
                          MaterialPageRoute(builder: (_) => const LoginScreen()))
                      : _uploading
                          ? null
                          : _placeOrder,
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    _prescriptionUploaded ? AppTheme.success : Colors.grey,
              ),
              child: _uploading
                  ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white))
                  : Text(
                      _prescriptionUploaded
                          ? '✅ تأكيد الطلب'
                          : 'ارفع الروشتة الأول',
                      style: const TextStyle(fontSize: 16)),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}

class _UploadOption extends StatelessWidget {
  final String emoji;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _UploadOption({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color.withOpacity(0.06),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: Text(emoji, style: const TextStyle(fontSize: 22)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: color,
                          fontSize: 14)),
                  Text(subtitle,
                      style: const TextStyle(
                          fontSize: 12, color: AppTheme.textSecondary)),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios_rounded, size: 14, color: color),
          ],
        ),
      ),
    );
  }
}

class _OrderPlacedView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: AppTheme.success.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Center(
                    child: Text('✅', style: TextStyle(fontSize: 50))),
              ),
              const SizedBox(height: 24),
              const Text('تم استلام طلبك!',
                  style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary)),
              const SizedBox(height: 10),
              const Text(
                'هيتواصل معاك الصيدلي خلال 5 دقائق للتأكيد والتوصيل',
                style: TextStyle(fontSize: 14, color: AppTheme.textSecondary),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                decoration: BoxDecoration(
                  color: AppTheme.success.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text('⏱️ وقت التوصيل المتوقع: 45-60 دقيقة',
                    style: TextStyle(color: AppTheme.success, fontWeight: FontWeight.w600)),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: () => Navigator.popUntil(context, (r) => r.isFirst),
                style: ElevatedButton.styleFrom(backgroundColor: AppTheme.success),
                child: const Text('الرجوع للرئيسية'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
