import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'app_theme.dart';
import 'providers.dart';
import 'widgets.dart';
import 'order_success_screen.dart';
import 'login_screen.dart';
import 'addresses_screen.dart';
import 'address_form_screen.dart';
import 'payment_methods_screen.dart';
import 'payment_method_form_screen.dart';
import 'api_service.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final _noteCtrl = TextEditingController();
  final _couponCtrl = TextEditingController();
  final _couponFocus = FocusNode();
  double _discount = 0;
  String? _appliedCoupon;
  bool _couponLoading = false;
  String? _couponError;
  String _selectedPayment = 'cash';
  Map<String, dynamic>? _selectedAddress;
  Map<String, dynamic>? _selectedPaymentMethod;
  bool _placing = false;

  void _clearCoupon() {
    setState(() {
      _couponCtrl.clear();
      _discount = 0;
      _appliedCoupon = null;
      _couponError = null;
    });
  }

  void _openCouponSheet(CartProvider cart, AuthProvider auth) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        final bottomInset = MediaQuery.of(ctx).viewInsets.bottom;
        return Padding(
          padding: EdgeInsets.only(bottom: bottomInset),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('كوبون الخصم',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                TextField(
                  controller: _couponCtrl,
                  autofocus: true,
                  style: const TextStyle(color: AppTheme.textPrimary),
                  cursorColor: AppTheme.primary,
                  decoration: const InputDecoration(
                    hintText: 'ادخل كود الخصم',
                    hintStyle: TextStyle(color: AppTheme.textSecondary),
                    prefixIcon: Icon(Icons.local_offer_outlined, color: AppTheme.primary),
                    filled: true,
                    fillColor: Color(0xFFF7F8FA),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(12)),
                      borderSide: BorderSide(color: AppTheme.divider),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(12)),
                      borderSide: BorderSide(color: AppTheme.divider),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(12)),
                      borderSide: BorderSide(color: AppTheme.primary, width: 1.2),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _couponLoading
                        ? null
                        : () {
                            Navigator.pop(ctx);
                            _applyCoupon(cart, auth);
                          },
                    child: _couponLoading
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white))
                        : const Text('تطبيق الكوبون'),
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _noteCtrl.dispose();
    _couponCtrl.dispose();
    _couponFocus.dispose();
    super.dispose();
  }


  Future<void> _applyCoupon(CartProvider cart, AuthProvider auth) async {
    final code = _couponCtrl.text.trim();
    if (code.isEmpty) {
      setState(() {
        _discount = 0;
        _appliedCoupon = null;
        _couponError = null;
      });
      return;
    }
    if (!auth.isLoggedIn) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('سجل الدخول لتفعيل الكوبون'), backgroundColor: AppTheme.error),
      );
      return;
    }
    setState(() {
      _couponLoading = true;
      _couponError = null;
    });
    try {
      final token = auth.token;
      if (token == null) throw Exception('no token');
      final res = await ApiService().applyCoupon(
        token: token,
        code: code,
        subtotal: cart.subtotal,
        activityType: cart.sourceType ?? 'unknown',
        restaurantId: cart.sourceId,
      );
      final data = res['data'] as Map<String, dynamic>?;
      final discount = (data?['discount'] as num?)?.toDouble() ?? 0;
      setState(() {
        _discount = discount;
        _appliedCoupon = code;
        _couponLoading = false;
      });
      if (discount > 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('تم تطبيق الكوبون ✅ خصم ${discount.toStringAsFixed(0)} ج'), backgroundColor: AppTheme.success),
        );
      }
    } catch (e) {
      setState(() {
        _discount = 0;
        _appliedCoupon = null;
        _couponLoading = false;
        _couponError = 'الكوبون غير صالح';
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('الكوبون غير صالح'), backgroundColor: AppTheme.error),
      );
    }
  }
  Future<void> _placeOrder(CartProvider cart, AuthProvider auth) async {
    if (!auth.isLoggedIn) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
      return;
    }
    if (_selectedAddress == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('اختر عنوان التوصيل'),
          backgroundColor: AppTheme.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    if (_selectedPayment == 'wallet' && _selectedPaymentMethod == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('اختر طريقة دفع (محفظة/انستا باي)'),
          backgroundColor: AppTheme.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() => _placing = true);

    try {
      final token = auth.token;
      if (token == null) throw Exception('no token');
      final payload = {
        'activity_type': cart.sourceType ?? 'unknown',
        'source_name': cart.sourceName,
        'address': _selectedAddress?['address'],
        'address_label': _selectedAddress?['label'],
        'address_landmark': _selectedAddress?['landmark'],
        'address_phone': _selectedAddress?['phone'],
        'address_phone_alt': _selectedAddress?['phone_alt'],
        'address_note': _selectedAddress?['note'],
        'payment_type': _selectedPayment == 'wallet' ? (_selectedPaymentMethod?['type'] ?? 'wallet') : 'cash',
        'payment_name': _selectedPaymentMethod?['name'],
        'payment_number': _selectedPaymentMethod?['number'],
        'notes': _noteCtrl.text.trim().isEmpty ? null : _noteCtrl.text.trim(),
        'coupon_code': _appliedCoupon,
        'restaurant_id': cart.sourceId,
        'items': cart.items.map((i) => {
          'name': i.name,
          'price': i.price,
          'quantity': i.quantity,
        }).toList(),
      };
      final res = await ApiService().createOrder(token, payload);
      final data = res['data'] as Map<String, dynamic>?;
      final orderId = data?['id']?.toString();

      if (!mounted) return;
      cart.clear();
      setState(() => _placing = false);

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => OrderSuccessScreen(orderId: orderId, etaMinutes: cart.sourceDeliveryTime)),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _placing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('حصل خطأ أثناء إرسال الطلب'), backgroundColor: AppTheme.error),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final auth = context.watch<AuthProvider>();

    if (cart.isEmpty) {
      return Scaffold(
        backgroundColor: AppTheme.background,
        appBar: AppBar(
          title: const Text('سلة المشتريات'),
          backgroundColor: AppTheme.surface,
          elevation: 0,
        ),
        body: const EmptyState(
          emoji: '🛒',
          title: 'السلة فاضية',
          subtitle: 'ضيف حاجات من المطاعم أو السوبرماركت',
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: Text('السلة (${cart.itemCount} عناصر)'),
        backgroundColor: AppTheme.surface,
        elevation: 0,
        actions: [
          TextButton.icon(
            onPressed: () => _showClearDialog(cart),
            icon: const Icon(Icons.delete_outline_rounded, size: 18, color: AppTheme.error),
            label: const Text('مسح الكل', style: TextStyle(color: AppTheme.error, fontSize: 13)),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Source badge
            if (cart.sourceName != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: AppTheme.primary.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.primary.withOpacity(0.2)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      cart.sourceType == 'restaurant' ? '🍽️' : '🛒',
                      style: const TextStyle(fontSize: 16),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      cart.sourceName!,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primary,
                          fontSize: 14),
                    ),
                  ],
                ),
              ),

            // Cart items
            const Text('العناصر',
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary)),
            const SizedBox(height: 12),

            ...cart.items.map((item) => _CartItemTile(item: item)),

            const SizedBox(height: 24),

            // Address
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

            // Coupon
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppTheme.divider),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 6)],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        height: 34,
                        width: 34,
                        decoration: BoxDecoration(
                          color: AppTheme.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.discount_outlined, color: AppTheme.primary),
                      ),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Text('كوبون الخصم',
                            style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.textPrimary)),
                      ),
                      if (_appliedCoupon != null && _discount > 0)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppTheme.success.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: const Text('مُطبّق',
                              style: TextStyle(
                                  color: AppTheme.success,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold)),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Text('اضغط لإدخال كود الخصم',
                      style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: OutlinedButton.icon(
                      onPressed: () => _openCouponSheet(cart, auth),
                      icon: const Icon(Icons.local_offer_outlined),
                      label: const Text('ادخل كود الخصم'),
                    ),
                  ),
                  if (_couponError != null) ...[
                    const SizedBox(height: 8),
                    Text(_couponError!, style: const TextStyle(color: AppTheme.error, fontSize: 12)),
                  ],
                  if (_appliedCoupon != null && _discount > 0) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppTheme.success.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppTheme.success.withOpacity(0.3)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.check_circle, color: AppTheme.success, size: 18),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text('تم التطبيق • خصم ${_discount.toStringAsFixed(0)} ج',
                                style: const TextStyle(color: AppTheme.success, fontSize: 12, fontWeight: FontWeight.bold)),
                          ),
                          TextButton(
                            onPressed: _clearCoupon,
                            child: const Text('إزالة', style: TextStyle(color: AppTheme.error, fontSize: 12)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Notes
            const Text('ملاحظات (اختياري)',
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary)),
            const SizedBox(height: 10),
            TextField(
              controller: _noteCtrl,
              maxLines: 2,
              decoration: const InputDecoration(
                hintText: 'مثلاً: بدون بصل، طابق 3...',
                prefixIcon: Icon(Icons.note_outlined, color: AppTheme.primary),
              ),
            ),
            const SizedBox(height: 24),

            // Payment method
            const Text('طريقة الدفع',
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary)),
            const SizedBox(height: 12),
            _PaymentOption(
              icon: '💵',
              title: 'كاش عند الاستلام',
              subtitle: 'ادفع لما توصل الطلب',
              value: 'cash',
              groupValue: _selectedPayment,
              onTap: () => setState(() => _selectedPayment = 'cash'),
            ),
            const SizedBox(height: 8),
            _PaymentOption(
              icon: '📱',
              title: 'محفظة / انستا باي',
              subtitle: _selectedPaymentMethod == null ? 'اختار طريقة الدفع' : '${_selectedPaymentMethod!['name'] ?? ''} • ${_selectedPaymentMethod!['number'] ?? ''}',
              value: 'wallet',
              groupValue: _selectedPayment,
              onTap: () => setState(() => _selectedPayment = 'wallet'),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      final res = await Navigator.push(context, MaterialPageRoute(builder: (_) => const PaymentMethodsScreen(selectMode: true)));
                      if (res != null) setState(() {
                        _selectedPaymentMethod = res as Map<String, dynamic>;
                        _selectedPayment = 'wallet';
                      });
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
                      if (res != null) setState(() {
                        _selectedPaymentMethod = res as Map<String, dynamic>;
                        _selectedPayment = 'wallet';
                      });
                    },
                    icon: const Icon(Icons.add),
                    label: const Text('إضافة طريقة'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Order summary
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 8,
                      offset: const Offset(0, 2))
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('ملخص الطلب',
                      style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textPrimary)),
                  const SizedBox(height: 14),
                  _SummaryRow(label: 'المجموع', value: '${cart.subtotal.toStringAsFixed(0)} ج'),
                  const SizedBox(height: 8),
                  _SummaryRow(label: 'رسوم التوصيل', value: '${cart.deliveryFee.toStringAsFixed(0)} ج'),
                  if (_discount > 0) ...[
                    const SizedBox(height: 8),
                    _SummaryRow(label: 'خصم الكوبون', value: '-${_discount.toStringAsFixed(0)} ج', color: AppTheme.success),
                  ],
                  const Divider(height: 20),
                  _SummaryRow(
                    label: 'الإجمالي',
                    value: '${(cart.subtotal + cart.deliveryFee - _discount).clamp(0, double.infinity).toStringAsFixed(0)} ج',
                    bold: true,
                    color: AppTheme.primary,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),

      // Order button
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ElevatedButton(
            onPressed: _placing ? null : () => _placeOrder(cart, auth),
            child: _placing
                ? const SizedBox(
                    height: 22,
                    width: 22,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white))
                : Text(
                    auth.isLoggedIn
                        ? 'تأكيد الطلب • ${(cart.subtotal + cart.deliveryFee - _discount).clamp(0, double.infinity).toStringAsFixed(0)} ج'
                        : '🔐 سجل الدخول عشان تكمل',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
          ),
        ),
      ),
    );
  }

  void _showClearDialog(CartProvider cart) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('مسح السلة؟'),
        content: const Text('هيتمسح كل العناصر في السلة. هتكمل؟'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
          ElevatedButton(
            onPressed: () { Navigator.pop(context); cart.clear(); },
            style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.error,
                minimumSize: const Size(0, 0),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10)),
            child: const Text('مسح'),
          ),
        ],
      ),
    );
  }
}

class _CartItemTile extends StatelessWidget {
  final item;

  const _CartItemTile({required this.item});

  @override
  Widget build(BuildContext context) {
    final cart = context.read<CartProvider>();

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 6)
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: AppTheme.primary.withOpacity(0.08),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(child: Text(item.emoji, style: const TextStyle(fontSize: 26))),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.name,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: AppTheme.textPrimary)),
                const SizedBox(height: 2),
                Text('${item.price.toStringAsFixed(0)} ج × ${item.quantity}',
                    style: const TextStyle(
                        fontSize: 12, color: AppTheme.textSecondary)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${item.subtotal.toStringAsFixed(0)} ج',
                style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: AppTheme.primary),
              ),
              const SizedBox(height: 4),
              QuantityControl(
                quantity: item.quantity,
                small: true,
                onIncrement: () => cart.addItem(item),
                onDecrement: () => cart.decrementItem(item.id),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;
  final Color? color;

  const _SummaryRow({
    required this.label,
    required this.value,
    this.bold = false,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: TextStyle(
                fontSize: bold ? 16 : 14,
                fontWeight: bold ? FontWeight.bold : FontWeight.normal,
                color: bold ? AppTheme.textPrimary : AppTheme.textSecondary)),
        Text(value,
            style: TextStyle(
                fontSize: bold ? 16 : 14,
                fontWeight: FontWeight.bold,
                color: color ?? AppTheme.textPrimary)),
      ],
    );
  }
}

class _PaymentOption extends StatelessWidget {
  final String icon;
  final String title;
  final String subtitle;
  final String value;
  final String groupValue;
  final VoidCallback onTap;

  const _PaymentOption({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.groupValue,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final selected = value == groupValue;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: selected ? AppTheme.primary.withOpacity(0.06) : AppTheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
              color: selected ? AppTheme.primary : AppTheme.divider,
              width: selected ? 1.5 : 1),
        ),
        child: Row(
          children: [
            Text(icon, style: const TextStyle(fontSize: 22)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: selected ? AppTheme.primary : AppTheme.textPrimary)),
                  Text(subtitle,
                      style: const TextStyle(
                          fontSize: 11, color: AppTheme.textSecondary)),
                ],
              ),
            ),
            Radio<String>(
              value: value,
              groupValue: groupValue,
              onChanged: (_) => onTap(),
              activeColor: AppTheme.primary,
            ),
          ],
        ),
      ),
    );
  }
}
