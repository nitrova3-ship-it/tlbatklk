import 'package:provider/provider.dart';
import 'api_service.dart';
import 'providers.dart';
import 'package:flutter/material.dart';
import 'app_theme.dart';
import 'order_tracking_screen.dart';
import 'order_rating_screen.dart';

class OrderDetailScreen extends StatelessWidget {
  final Map<String, dynamic> order;
  final String statusLabel;

  const OrderDetailScreen({super.key, required this.order, required this.statusLabel});

  Future<void> _cancelOrder(BuildContext context, Map<String, dynamic> order) async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    if (!auth.isLoggedIn || auth.token == null) return;
    final reason = await _askCancelReason(context);
    if (reason == null || reason.trim().isEmpty) return;
    try {
      await ApiService().cancelOrder(auth.token!, order['id'].toString(), reason: reason.trim());
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم إلغاء الطلب'), backgroundColor: AppTheme.success));
      Navigator.pop(context);
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('لا يمكن إلغاء الطلب الآن'), backgroundColor: AppTheme.error));
    }
  }

  Future<String?> _askCancelReason(BuildContext context) async {
    final controller = TextEditingController();
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 16,
          bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('سبب إلغاء الطلب', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'اكتب السبب',
                hintText: 'مثال: غيرت رأيي أو أريد التعديل على الطلب',
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () => Navigator.of(sheetContext).pop(controller.text),
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.error),
              child: const Text('تأكيد الإلغاء'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = (order['items'] as List?) ?? [];
    final address = order['address']?.toString() ?? '';
    final paymentType = order['payment_type']?.toString() ?? '';
    final paymentName = order['payment_name']?.toString() ?? '';
    final paymentNumber = order['payment_number']?.toString() ?? '';
    final notes = order['notes']?.toString() ?? '';
    final prescriptionImage = order['prescription_image']?.toString();
    final total = order['total'] ?? 0;
    final cancellationReason = order['cancellation_reason']?.toString() ?? '';
    final cancelledBy = order['cancelled_by']?.toString() ?? '';

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('تفاصيل الطلب'),
        backgroundColor: AppTheme.surface,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _HeaderCard(
              orderId: order['id']?.toString() ?? '-',
              statusLabel: statusLabel,
              createdAt: order['created_at']?.toString() ?? '',
              total: total.toString(),
            ),
            const SizedBox(height: 16),

            _SectionTitle('العناصر'),
            const SizedBox(height: 8),
            ...items.map((i) => _ItemRow(
              name: i['name']?.toString() ?? 'عنصر',
              qty: (i['quantity'] ?? 1).toString(),
              price: (i['price'] ?? 0).toString(),
            )),

            const SizedBox(height: 14),
            _InfoCard(
              title: 'عنوان التوصيل',
              icon: Icons.location_on_outlined,
              content: address.isEmpty ? 'غير محدد' : address,
            ),

            const SizedBox(height: 12),
            _InfoCard(
              title: 'طريقة الدفع',
              icon: Icons.credit_card,
              content: _formatPayment(paymentType, paymentName, paymentNumber),
            ),

            if (notes.isNotEmpty) ...[
              const SizedBox(height: 12),
              _InfoCard(
                title: 'ملاحظات',
                icon: Icons.notes_rounded,
                content: notes,
              ),
            ],

            if (order['status']?.toString() == 'cancelled') ...[
              _InfoCard(
                title: 'حالة الإلغاء',
                icon: Icons.cancel_outlined,
                content: cancellationReason.isNotEmpty
                    ? 'تم إلغاء الطلب${cancelledBy.isNotEmpty ? ' بواسطة ${_cancelledByLabel(cancelledBy)}' : ''}\nالسبب: $cancellationReason'
                    : 'تم إلغاء الطلب${cancelledBy.isNotEmpty ? ' بواسطة ${_cancelledByLabel(cancelledBy)}' : ''}',
              ),
              const SizedBox(height: 12),
            ],

            if (prescriptionImage != null && prescriptionImage.isNotEmpty) ...[
              const SizedBox(height: 12),
              _SectionTitle('صورة الروشتة'),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.network(prescriptionImage, height: 200, width: double.infinity, fit: BoxFit.cover),
              ),
            ],

            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppTheme.divider),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('الإجمالي', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  Text('$total ج', style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primary, fontSize: 16)),
                ],
              ),
            ),
            if (order['can_rate'] == true) ...[
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: () async {
                  final ok = await Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => OrderRatingScreen(orderId: order['id'].toString())),
                  );
                  if (ok == true && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('تم إرسال تقييمك'), backgroundColor: AppTheme.success),
                    );
                  }
                },
                icon: const Icon(Icons.star_rounded),
                label: const Text('قيّم الطلب'),
              ),
            ],

            if ((order['can_cancel'] == true) || (order['status']?.toString() == 'pending') || (order['status']?.toString() == 'new') || (order['status']?.toString() == 'order_new')) ...[
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () => _cancelOrder(context, order),
                icon: const Icon(Icons.close_rounded, color: AppTheme.error),
                label: const Text('إلغاء الطلب', style: TextStyle(color: AppTheme.error)),
                style: OutlinedButton.styleFrom(side: const BorderSide(color: AppTheme.error)),
              ),
            ],

            const SizedBox(height: 14),
            OutlinedButton(
              onPressed: () {
                if (order['id'] == null) return;
                Navigator.push(context, MaterialPageRoute(builder: (_) => OrderTrackingScreen(orderId: order['id'].toString())));
              },
              child: const Text('تتبع الطلب 📍'),
            ),
          ],
        ),
      ),
    );
  }

  String _formatPayment(String type, String name, String number) {
    if (type.isEmpty || type == 'cash') return 'نقداً عند الاستلام';
    final label = type == 'instapay' ? 'انستا باي' : 'محفظة';
    final details = [name, number].where((e) => e.isNotEmpty).join(' - ');
    return details.isEmpty ? label : '$label ($details)';
  }

  String _cancelledByLabel(String value) {
    return switch (value) {
      'driver' => 'السائق',
      'customer' => 'العميل',
      _ => value,
    };
  }
}

class _HeaderCard extends StatelessWidget {
  final String orderId;
  final String statusLabel;
  final String createdAt;
  final String total;

  const _HeaderCard({
    required this.orderId,
    required this.statusLabel,
    required this.createdAt,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: AppTheme.subtleShadow,
        border: Border.all(color: AppTheme.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(statusLabel, style: const TextStyle(color: AppTheme.primary, fontWeight: FontWeight.bold, fontSize: 12)),
              ),
              const Spacer(),
              Text('#$orderId', style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
            ],
          ),
          const SizedBox(height: 10),
          Text(createdAt, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('إجمالي الطلب', style: TextStyle(fontWeight: FontWeight.w600)),
              Text('$total ج', style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primary, fontSize: 16)),
            ],
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle(this.title);

  @override
  Widget build(BuildContext context) {
    return Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15));
  }
}

class _ItemRow extends StatelessWidget {
  final String name;
  final String qty;
  final String price;

  const _ItemRow({required this.name, required this.qty, required this.price});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.divider),
      ),
      child: Row(
        children: [
          Expanded(child: Text(name, style: const TextStyle(fontWeight: FontWeight.w600))),
          Text('x$qty', style: const TextStyle(color: AppTheme.textSecondary)),
          const SizedBox(width: 12),
          Text('$price ج', style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final String content;

  const _InfoCard({required this.title, required this.icon, required this.content});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.divider),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppTheme.primary.withOpacity(0.08),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 18, color: AppTheme.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppTheme.textSecondary)),
                const SizedBox(height: 4),
                Text(content, style: const TextStyle(fontSize: 13, color: AppTheme.textPrimary)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
