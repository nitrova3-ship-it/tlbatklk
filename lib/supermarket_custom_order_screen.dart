import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'app_theme.dart';
import 'providers.dart';
import 'api_service.dart';
import 'order_success_screen.dart';

class SupermarketCustomOrderScreen extends StatefulWidget {
  const SupermarketCustomOrderScreen({super.key});

  @override
  State<SupermarketCustomOrderScreen> createState() => _SupermarketCustomOrderScreenState();
}

class _SupermarketCustomOrderScreenState extends State<SupermarketCustomOrderScreen> {
  final _textCtrl = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _textCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final auth = context.read<AuthProvider>();
    if (!auth.isLoggedIn || auth.token == null) return;
    final text = _textCtrl.text.trim();
    if (text.isEmpty) return;
    setState(() => _loading = true);
    try {
      final res = await ApiService().createOrder(auth.token!, {
        'activity_type': 'supermarket',
        'source_name': 'طلب خاص',
        'notes': 'طلب خاص: $text',
        'items': [
          {'name': 'طلب خاص', 'price': 0, 'quantity': 1}
        ],
      });
      final data = res['data'] as Map<String, dynamic>?;
      final orderId = data?['id']?.toString();
      if (!mounted) return;
      setState(() => _loading = false);
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => OrderSuccessScreen(orderId: orderId, etaMinutes: 30)),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('حصل خطأ أثناء إرسال الطلب'), backgroundColor: AppTheme.error),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('طلب مخصص'),
        backgroundColor: AppTheme.surface,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('اكتب طلبك', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            TextField(
              controller: _textCtrl,
              maxLines: 6,
              decoration: const InputDecoration(
                hintText: 'اكتب كل احتياجاتك بالتفصيل...',
              ),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _loading ? null : _submit,
                child: _loading
                    ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Text('إرسال الطلب', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
