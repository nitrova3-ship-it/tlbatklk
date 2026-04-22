import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'app_theme.dart';
import 'api_service.dart';
import 'providers.dart';

class OrderTrackingScreen extends StatefulWidget {
  final String orderId;
  const OrderTrackingScreen({super.key, required this.orderId});

  @override
  State<OrderTrackingScreen> createState() => _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends State<OrderTrackingScreen> {
  final ApiService _api = ApiService();

  Future<Map<String, dynamic>?> _load() async {
    final token = context.read<AuthProvider>().token;
    if (token == null) return null;
    final res = await _api.fetchOrders(token, page: 1, perPage: 50);
    final list = List<Map<String, dynamic>>.from(res['data'] ?? []);
    return list.firstWhere(
      (o) => o['id']?.toString() == widget.orderId,
      orElse: () => {},
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('تتبع الطلب'),
        backgroundColor: AppTheme.surface,
        elevation: 0,
      ),
      body: FutureBuilder<Map<String, dynamic>?>(
        future: _load(),
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final order = snapshot.data ?? {};
          if (order.isEmpty) {
            return const Center(child: Text('لم يتم العثور على الطلب'));
          }
          final status = order['status']?.toString() ?? 'pending';
          final cancellationReason = order['cancellation_reason']?.toString() ?? '';
          final cancelledBy = order['cancelled_by']?.toString() ?? '';
          final steps = _steps(status);

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: AppTheme.subtleShadow,
                    border: Border.all(color: AppTheme.divider),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('طلب #${order['id']}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppTheme.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(_statusLabel(status), style: const TextStyle(color: AppTheme.primary, fontWeight: FontWeight.bold, fontSize: 12)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                if (status == 'cancelled') ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.error.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppTheme.error.withOpacity(0.25)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('تم إلغاء الطلب', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppTheme.error)),
                        if (cancelledBy.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text('بواسطة: ${_cancelledByLabel(cancelledBy)}', style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                        ],
                        if (cancellationReason.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text('السبب: $cancellationReason', style: const TextStyle(fontSize: 13, color: AppTheme.textPrimary, fontWeight: FontWeight.w600)),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                _Timeline(steps: steps),
              ],
            ),
          );
        },
      ),
    );
  }

  List<_Step> _steps(String status) {
    if (status == 'cancelled') {
      return [
        _Step('✅', 'تم استلام الطلب', true),
        _Step('❌', 'تم إلغاء الطلب', true),
      ];
    }
    final order = ['pending', 'processing', 'on_the_way', 'delivered'];
    final currentIndex = order.indexOf(status);
    return [
      _Step('✅', 'تم استلام الطلب', currentIndex >= 0),
      _Step('👨‍🍳', 'جاري التحضير', currentIndex >= 1),
      _Step('🛵', 'في الطريق إليك', currentIndex >= 2),
      _Step('🏠', 'تم التوصيل', currentIndex >= 3),
    ];
  }

  String _statusLabel(String status) {
    return switch (status) {
      'pending' => 'طلب جديد',
      'processing' => 'جاري التحضير',
      'on_the_way' => 'في الطريق',
      'delivered' => 'تم التوصيل',
      'cancelled' => 'ملغي',
      _ => status,
    };
  }

  String _cancelledByLabel(String value) {
    return switch (value) {
      'driver' => 'السائق',
      'customer' => 'العميل',
      _ => value,
    };
  }
}

class _Timeline extends StatelessWidget {
  final List<_Step> steps;
  const _Timeline({required this.steps});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.divider),
      ),
      child: Column(
        children: steps.asMap().entries.map((entry) {
          final i = entry.key;
          final step = entry.value;
          return Row(
            children: [
              Column(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: step.done ? AppTheme.success.withOpacity(0.12) : AppTheme.background,
                      shape: BoxShape.circle,
                      border: Border.all(color: step.done ? AppTheme.success : AppTheme.divider),
                    ),
                    child: Center(child: Text(step.icon, style: const TextStyle(fontSize: 16))),
                  ),
                  if (i < steps.length - 1)
                    Container(
                      width: 2,
                      height: 22,
                      color: step.done ? AppTheme.success : AppTheme.divider,
                    ),
                ],
              ),
              const SizedBox(width: 12),
              Text(
                step.title,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: step.done ? FontWeight.bold : FontWeight.normal,
                  color: step.done ? AppTheme.textPrimary : AppTheme.textSecondary,
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }
}

class _Step {
  final String icon;
  final String title;
  final bool done;
  _Step(this.icon, this.title, this.done);
}
