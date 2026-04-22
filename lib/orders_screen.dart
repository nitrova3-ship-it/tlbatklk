import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'app_theme.dart';
import 'widgets.dart';
import 'api_service.dart';
import 'providers.dart';
import 'order_detail_screen.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  final ApiService _api = ApiService();
  List<Map<String, dynamic>> _orders = [];
  List<Map<String, dynamic>> _allOrders = [];
  bool _loading = true;
  String _statusFilter = '';
  String _typeFilter = '';
  String? _lastToken;
  Timer? _timer;
  final Map<String, String> _lastStatusById = {};

  @override
  void initState() {
    super.initState();
    _lastToken = context.read<AuthProvider>().token;
    _refresh();
    _timer = Timer.periodic(const Duration(seconds: 20), (_) => _refresh(silent: true));
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _refresh({bool silent = false}) async {
    final token = context.read<AuthProvider>().token;
    if (token == null) {
      if (mounted) {
        setState(() {
          _orders = [];
          _allOrders = [];
          _loading = false;
          _lastStatusById.clear();
        });
      }
      return;
    }

    if (!silent && mounted) setState(() => _loading = true);
    try {
      final res = await _api.fetchOrders(token);
      final list = List<Map<String, dynamic>>.from(res['data'] ?? []);
      if (!mounted) return;
      _detectChanges(list);
      setState(() {
        _allOrders = list;
        _orders = _applyLocalFilters(list);
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  List<Map<String, dynamic>> _applyLocalFilters(List<Map<String, dynamic>> list) {
    var filtered = list;
    if (_statusFilter.isNotEmpty) {
      filtered = filtered.where((o) => (o['status']?.toString() ?? '') == _statusFilter).toList();
    }
    if (_typeFilter.isNotEmpty) {
      filtered = filtered.where((o) => (o['activity_type']?.toString() ?? '') == _typeFilter).toList();
    }
    return filtered;
  }

  void _applyFilters({String? status, String? type}) {
    setState(() {
      if (status != null) _statusFilter = status;
      if (type != null) _typeFilter = type;
      _orders = _applyLocalFilters(_allOrders);
    });
  }

  void _detectChanges(List<Map<String, dynamic>> list) {
    for (final order in list) {
      final id = order['id']?.toString() ?? '';
      final status = order['status']?.toString() ?? '';
      if (id.isEmpty) continue;
      if (_lastStatusById.containsKey(id) && _lastStatusById[id] != status) {
        final reason = order['cancellation_reason']?.toString();
        final message = status == 'cancelled' && reason != null && reason.isNotEmpty
            ? 'تم إلغاء الطلب #$id. السبب: $reason'
            : 'تم تحديث حالة الطلب #$id إلى ${_statusLabel(status)}';
        _showInAppNotification(message, status: status);
      } else if (!_lastStatusById.containsKey(id)) {
        _showInAppNotification('تم إنشاء طلب جديد #$id', status: status);
      }
      _lastStatusById[id] = status;
    }
  }

  void _showInAppNotification(String message, {required String status}) {
    if (!mounted) return;
    if (status == 'delivered') return;
    context.read<NotificationsProvider>().addLocal(message);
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

  @override
  Widget build(BuildContext context) {
    final token = context.watch<AuthProvider>().token;
    if (token != _lastToken) {
      _lastToken = token;
      WidgetsBinding.instance.addPostFrameCallback((_) => _refresh());
    }

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('طلباتي'),
        backgroundColor: AppTheme.surface,
        elevation: 0,
        automaticallyImplyLeading: false,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                _FiltersBar(
                  status: _statusFilter,
                  type: _typeFilter,
                  onChanged: (s, t) => _applyFilters(status: s, type: t),
                ),
                Expanded(
                  child: _orders.isEmpty
                      ? const EmptyState(
                          emoji: '📦',
                          title: 'مفيش طلبات لحد دلوقتي',
                          subtitle: 'ابدأ أول طلب من الرئيسية',
                        )
                      : RefreshIndicator(
                          onRefresh: _refresh,
                          child: ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: _orders.length,
                            itemBuilder: (context, i) {
                              final order = _orders[i];
                              return _OrderCard(order: order, statusLabel: _statusLabel(order['status']?.toString() ?? ''));
                            },
                          ),
                        ),
                ),
              ],
            ),
    );
  }
}

class _FiltersBar extends StatelessWidget {
  final String status;
  final String type;
  final void Function(String status, String type) onChanged;

  const _FiltersBar({required this.status, required this.type, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppTheme.surface,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: DropdownButtonFormField<String>(
              value: status.isEmpty ? null : status,
              items: const [
                DropdownMenuItem(value: 'pending', child: Text('طلب جديد')),
                DropdownMenuItem(value: 'processing', child: Text('جاري التحضير')),
                DropdownMenuItem(value: 'on_the_way', child: Text('في الطريق')),
                DropdownMenuItem(value: 'delivered', child: Text('تم التوصيل')),
                DropdownMenuItem(value: 'cancelled', child: Text('ملغي')),
              ],
              onChanged: (v) => onChanged(v ?? '', type),
              decoration: const InputDecoration(hintText: 'الحالة', isDense: true),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: DropdownButtonFormField<String>(
              value: type.isEmpty ? null : type,
              items: const [
                DropdownMenuItem(value: 'restaurant', child: Text('مطاعم')),
                DropdownMenuItem(value: 'supermarket', child: Text('سوبرماركت')),
                DropdownMenuItem(value: 'pharmacy', child: Text('صيدلية')),
              ],
              onChanged: (v) => onChanged(status, v ?? ''),
              decoration: const InputDecoration(hintText: 'النوع', isDense: true),
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            onPressed: () => onChanged('', ''),
            icon: const Icon(Icons.filter_alt_off_outlined),
          )
        ],
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  final Map<String, dynamic> order;
  final String statusLabel;

  const _OrderCard({required this.order, required this.statusLabel});

  @override
  Widget build(BuildContext context) {
    final status = order['status']?.toString() ?? 'pending';
    final cancellationReason = order['cancellation_reason']?.toString() ?? '';
    final statusColor = status == 'delivered'
        ? AppTheme.success
        : status == 'cancelled'
            ? AppTheme.error
            : AppTheme.primary;
    final items = (order['items'] as List?) ?? [];
    final itemsText = items.map((e) => e['name']).where((e) => e != null).join('، ');

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => OrderDetailScreen(order: order, statusLabel: statusLabel)),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8, offset: const Offset(0, 2))],
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: AppTheme.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(child: Text(order['activity_type'] == 'restaurant' ? '🍽️' : order['activity_type'] == 'pharmacy' ? '💊' : '🛒', style: const TextStyle(fontSize: 22))),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(order['source_name']?.toString() ?? 'طلب', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppTheme.textPrimary)),
                        const SizedBox(height: 2),
                        Text(order['created_at']?.toString() ?? '', style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      statusLabel,
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: statusColor),
                    ),
                  ),
                ],
              ),
              const Divider(height: 16),
              Text(itemsText, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary), maxLines: 1, overflow: TextOverflow.ellipsis),
              if (status == 'cancelled' && cancellationReason.isNotEmpty) ...[
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppTheme.error.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.error.withOpacity(0.25)),
                  ),
                  child: Text('سبب الإلغاء: $cancellationReason', style: const TextStyle(fontSize: 12, color: AppTheme.error, fontWeight: FontWeight.w600)),
                ),
              ],
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('#${order['id']}', style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                  Text('${(order['total'] ?? 0).toString()} ج', style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primary, fontSize: 15)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
