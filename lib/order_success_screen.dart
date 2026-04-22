import 'package:flutter/material.dart';
import 'app_theme.dart';
import 'home_screen.dart';
import 'order_tracking_screen.dart';

class OrderSuccessScreen extends StatefulWidget {
  final String? orderId;
  final int? etaMinutes;
  const OrderSuccessScreen({super.key, this.orderId, this.etaMinutes});

  @override
  State<OrderSuccessScreen> createState() => _OrderSuccessScreenState();
}

class _OrderSuccessScreenState extends State<OrderSuccessScreen>
    with TickerProviderStateMixin {
  late AnimationController _scaleCtrl;
  late AnimationController _fadeCtrl;
  late Animation<double> _scaleAnim;
  late Animation<double> _fadeAnim;

  String get _orderNumber => widget.orderId != null ? '#${widget.orderId}' : '#طلبك';

  @override
  void initState() {
    super.initState();
    _scaleCtrl =
        AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _fadeCtrl =
        AnimationController(vsync: this, duration: const Duration(milliseconds: 400));
    _scaleAnim = CurvedAnimation(parent: _scaleCtrl, curve: Curves.elasticOut);
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeIn);
    _scaleCtrl.forward().then((_) => _fadeCtrl.forward());
  }

  @override
  void dispose() {
    _scaleCtrl.dispose();
    _fadeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              // Success icon
              ScaleTransition(
                scale: _scaleAnim,
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: AppTheme.success.withOpacity(0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: Text('✅', style: TextStyle(fontSize: 60)),
                  ),
                ),
              ),
              const SizedBox(height: 28),

              FadeTransition(
                opacity: _fadeAnim,
                child: Column(
                  children: [
                    const Text(
                      'تم تأكيد طلبك! 🎉',
                      style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textPrimary),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'رقم الطلب: $_orderNumber',
                      style: const TextStyle(
                          fontSize: 16,
                          color: AppTheme.textSecondary,
                          fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 24),

                    // Timeline
                    _buildTimeline(),
                    const SizedBox(height: 28),

                    // ETA card
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppTheme.surface,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 10)
                        ],
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: const [
                              Icon(Icons.access_time_rounded,
                                  color: AppTheme.primary, size: 20),
                              SizedBox(width: 8),
                              Text('الوقت المتوقع للتوصيل',
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: AppTheme.textPrimary)),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            widget.etaMinutes != null
                                ? '${widget.etaMinutes} دقيقة'
                                : '30 - 45 دقيقة',
                            style: const TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.primary),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'هتوصلك رسالة لما الطلب يطلع',
                            style: TextStyle(
                                fontSize: 12, color: AppTheme.textSecondary),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const Spacer(),

              // Buttons
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (_) => const HomeScreen()),
                    (route) => false,
                  );
                },
                child: const Text('الرجوع للرئيسية'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () {
                  if (widget.orderId == null) return;
                  Navigator.push(context, MaterialPageRoute(builder: (_) => OrderTrackingScreen(orderId: widget.orderId!)));
                },
                child: const Text('تتبع طلبي 📍'),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTimeline() {
    final steps = [
      {'icon': '✅', 'title': 'تم استلام الطلب', 'done': true},
      {'icon': '👨‍🍳', 'title': 'جاري التحضير', 'done': true},
      {'icon': '🛵', 'title': 'في الطريق إليك', 'done': false},
      {'icon': '🏠', 'title': 'تم التوصيل', 'done': false},
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: steps.asMap().entries.map((entry) {
          final i = entry.key;
          final step = entry.value;
          final isDone = step['done'] as bool;
          return Row(
            children: [
              Column(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: isDone
                          ? AppTheme.success.withOpacity(0.12)
                          : AppTheme.background,
                      shape: BoxShape.circle,
                      border: Border.all(
                          color:
                              isDone ? AppTheme.success : AppTheme.divider),
                    ),
                    child: Center(
                        child: Text(step['icon'] as String,
                            style: const TextStyle(fontSize: 16))),
                  ),
                  if (i < steps.length - 1)
                    Container(
                      width: 2,
                      height: 20,
                      color: isDone ? AppTheme.success : AppTheme.divider,
                    ),
                ],
              ),
              const SizedBox(width: 12),
              Text(
                step['title'] as String,
                style: TextStyle(
                    fontSize: 13,
                    fontWeight:
                        isDone ? FontWeight.bold : FontWeight.normal,
                    color: isDone ? AppTheme.textPrimary : AppTheme.textSecondary),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }
}
