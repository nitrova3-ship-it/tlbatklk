import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'app_theme.dart';
import 'models.dart';
import 'providers.dart';
import 'api_service.dart';

// ══════════════════════════════════════════════════════════
//  SECTION TITLE
// ══════════════════════════════════════════════════════════
class SectionTitle extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onAction;

  const SectionTitle({super.key, required this.title, this.action, this.onAction});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppTheme.textPrimary, letterSpacing: -0.3)),
        if (action != null)
          GestureDetector(
            onTap: onAction,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: AppTheme.primary.withOpacity(0.08),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(action!, style: const TextStyle(color: AppTheme.primary, fontSize: 12, fontWeight: FontWeight.w700)),
            ),
          ),
      ],
    );
  }
}

// ══════════════════════════════════════════════════════════
//  RESTAURANT CARD  (Talabat-style)
// ══════════════════════════════════════════════════════════
class RestaurantCard extends StatelessWidget {
  final Restaurant restaurant;
  final VoidCallback onTap;

  const RestaurantCard({super.key, required this.restaurant, required this.onTap});

  Color get _brandColor {
    try { return Color(int.parse(restaurant.bgColor.replaceFirst('#', '0xFF'))); }
    catch (_) { return AppTheme.primary; }
  }

  // deterministic gradient per restaurant
  List<Color> get _gradient {
    final c = _brandColor;
    return [c.withOpacity(0.85), c.withOpacity(0.45), Colors.transparent];
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(18),
          boxShadow: AppTheme.cardShadow,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Image area ─────────────────────────────────────────────
              SizedBox(
                height: 155,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    // Background image or gradient
                    if (restaurant.image != null)
                      Image.network(
                        restaurant.image!,
                        fit: BoxFit.cover,
                      )
                    else
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [_brandColor.withOpacity(0.18), _brandColor.withOpacity(0.05)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                      ),
                    // Decorative circles
                    Positioned(
                      right: -20, top: -20,
                      child: Container(
                        width: 130, height: 130,
                        decoration: BoxDecoration(shape: BoxShape.circle, color: _brandColor.withOpacity(0.07)),
                      ),
                    ),
                    Positioned(
                      right: 20, bottom: -30,
                      child: Container(
                        width: 80, height: 80,
                        decoration: BoxDecoration(shape: BoxShape.circle, color: _brandColor.withOpacity(0.05)),
                      ),
                    ),
                    // Main emoji
                    Center(child: Text(restaurant.emoji, style: const TextStyle(fontSize: 68))),
                    // Bottom gradient overlay
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.bottomCenter, end: Alignment.topCenter,
                            colors: [Colors.black.withOpacity(0.35), Colors.transparent],
                            stops: const [0.0, 0.6],
                          ),
                        ),
                      ),
                    ),
                    // Closed overlay
                    if (!restaurant.isOpen)
                      Container(
                        color: Colors.black.withOpacity(0.52),
                        child: const Center(
                          child: Text('مغلق حالياً', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800)),
                        ),
                      ),
                    // Tag badge (top right)
                    if (restaurant.tags.isNotEmpty)
                      Positioned(
                        top: 10, left: 10,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                          decoration: BoxDecoration(
                            color: _brandColor,
                            borderRadius: BorderRadius.circular(8),
                            boxShadow: [BoxShadow(color: _brandColor.withOpacity(0.5), blurRadius: 6, offset: const Offset(0, 2))],
                          ),
                          child: Text(restaurant.tags.first, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800)),
                        ),
                      ),
                    // Rating badge (bottom left, on overlay)
                    Positioned(
                      bottom: 8, left: 10,
                      child: Row(
                        children: [
                          const Icon(Icons.star_rounded, color: Color(0xFFF9A825), size: 14),
                          const SizedBox(width: 3),
                          Text(
                            '${restaurant.rating}  (${restaurant.reviewCount}+)',
                            style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
                    // Favourite icon
                    Positioned(
                      top: 10, right: 10,
                      child: FavoriteButton(restaurantId: restaurant.id),
                    ),
                  ],
                ),
              ),

              // ── Info area ──────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(restaurant.name,
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppTheme.textPrimary, letterSpacing: -0.2)),
                    const SizedBox(height: 3),
                    Text(restaurant.cuisine,
                        style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary, fontWeight: FontWeight.w500)),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        _InfoPill(icon: Icons.access_time_rounded, label: '${restaurant.deliveryTime} دقيقة', color: AppTheme.primary),
                        const SizedBox(width: 6),
                        _InfoPill(icon: Icons.delivery_dining_rounded, label: '${restaurant.deliveryFee == 0 ? "مجاني" : "${restaurant.deliveryFee.toStringAsFixed(0)} ج"} توصيل', color: AppTheme.success),
                        const SizedBox(width: 6),
                        _InfoPill(icon: Icons.shopping_bag_outlined, label: 'أدنى ${restaurant.minimumOrder.toStringAsFixed(0)} ج', color: AppTheme.textSecondary),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class FavoriteButton extends StatefulWidget {
  final String restaurantId;
  const FavoriteButton({super.key, required this.restaurantId});

  @override
  State<FavoriteButton> createState() => _FavoriteButtonState();
}

class _FavoriteButtonState extends State<FavoriteButton> {
  final ApiService _api = ApiService();
  bool _isFavorite = false;
  String? _favoriteId;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final token = context.read<AuthProvider>().token;
    if (token == null) return;
    try {
      final favs = await _api.fetchFavorites(token);
      final match = favs.firstWhere(
        (f) => (f['restaurant']?['id']?.toString() ?? '') == widget.restaurantId,
        orElse: () => {},
      );
      if (match.isNotEmpty) {
        setState(() {
          _isFavorite = true;
          _favoriteId = match['id']?.toString();
        });
      }
    } catch (_) {}
  }

  Future<void> _toggle() async {
    final token = context.read<AuthProvider>().token;
    if (token == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('سجّل دخولك أولاً')),
      );
      return;
    }
    try {
      if (_isFavorite && _favoriteId != null) {
        await _api.removeFavorite(token, _favoriteId!);
        setState(() {
          _isFavorite = false;
          _favoriteId = null;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم حذف المطعم من المفضلة')),
        );
      } else {
        final res = await _api.addFavorite(token, widget.restaurantId);
        final fav = res['data'] as Map<String, dynamic>?;
        setState(() {
          _isFavorite = true;
          _favoriteId = fav?['id']?.toString();
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم إضافة المطعم للمفضلة')),
        );
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _toggle,
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.9),
          shape: BoxShape.circle,
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 6)],
        ),
        child: Icon(_isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded, size: 16, color: AppTheme.rose),
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _InfoPill({required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(label, style: TextStyle(fontSize: 10, color: color, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════
//  MENU ITEM CARD
// ══════════════════════════════════════════════════════════
class MenuItemCard extends StatelessWidget {
  final MenuItem item;
  final String restaurantId;
  final String restaurantName;
  final int? deliveryTime;
  final bool isOpen;

  const MenuItemCard({super.key, required this.item, required this.restaurantId, required this.restaurantName, this.deliveryTime, this.isOpen = true});

  @override
  Widget build(BuildContext context) {
    return Consumer<CartProvider>(
      builder: (context, cart, _) {
        final itemId = '${restaurantId}_${item.id}';
        final qty = cart.getQuantity(itemId);

        return Container(
          margin: const EdgeInsets.only(bottom: 1),
          color: AppTheme.surface,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              // ── Details ───────────────────────────────────────────
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (item.isPopular)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Row(
                          children: [
                            const Icon(Icons.local_fire_department_rounded, size: 12, color: Color(0xFFFF6000)),
                            const SizedBox(width: 3),
                            const Text('الأكثر طلباً', style: TextStyle(fontSize: 10, color: Color(0xFFFF6000), fontWeight: FontWeight.w700)),
                          ],
                        ),
                      ),
                    Text(item.name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
                    const SizedBox(height: 4),
                    Text(item.description,
                        style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary, height: 1.4),
                        maxLines: 2, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 10),
                    Text('${item.price.toStringAsFixed(0)} ج',
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppTheme.primary)),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              // ── Image + Add btn ──────────────────────────────────
              Column(
                children: [
                  Container(
                    width: 88,
                    height: 88,
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceAlt,
                      borderRadius: BorderRadius.circular(14),
                      image: item.image != null
                          ? DecorationImage(image: NetworkImage(item.image!), fit: BoxFit.cover)
                          : null,
                    ),
                    child: item.image == null ? Center(child: Text(item.emoji, style: const TextStyle(fontSize: 44))) : null,
                  ),
                  const SizedBox(height: 8),
                  if (!isOpen)
                    Container(
                      width: 88,
                      padding: const EdgeInsets.symmetric(vertical: 7),
                      decoration: BoxDecoration(
                        color: AppTheme.divider,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Center(child: Text('مغلق', style: TextStyle(color: AppTheme.textSecondary, fontWeight: FontWeight.w700, fontSize: 12))),
                    )
                  else if (qty == 0)
                    GestureDetector(
                      onTap: () => cart.addItem(CartItem(
                        id: itemId, name: item.name, price: item.price,
                        emoji: item.emoji, sourceType: 'restaurant', sourceName: restaurantName, sourceId: restaurantId,
                        sourceDeliveryTime: deliveryTime,
                      )),
                      child: Container(
                        width: 88,
                        padding: const EdgeInsets.symmetric(vertical: 7),
                        decoration: BoxDecoration(
                          color: AppTheme.primary,
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: AppTheme.primaryShadow,
                        ),
                        child: const Center(child: Text('إضافة', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13))),
                      ),
                    )
                  else
                    SizedBox(
                      width: 88,
                      child: QuantityControl(
                        quantity: qty,
                        onIncrement: () => cart.addItem(CartItem(
                          id: itemId, name: item.name, price: item.price,
                          emoji: item.emoji, sourceType: 'restaurant', sourceName: restaurantName, sourceId: restaurantId,
                          sourceDeliveryTime: deliveryTime,
                        )),
                        onDecrement: () => cart.decrementItem(itemId),
                      ),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

// ══════════════════════════════════════════════════════════
//  PRODUCT CARD  (supermarket)
// ══════════════════════════════════════════════════════════
class ProductCard extends StatelessWidget {
  final Product product;
  final String categoryId;

  const ProductCard({super.key, required this.product, required this.categoryId});

  @override
  Widget build(BuildContext context) {
    return Consumer<CartProvider>(
      builder: (context, cart, _) {
        final itemId = 'sm_${categoryId}_${product.id}';
        final qty = cart.getQuantity(itemId);

        return Container(
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.circular(14),
            boxShadow: AppTheme.cardShadow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image area
              Expanded(
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (product.image != null)
                        Image.network(product.image!, fit: BoxFit.cover)
                      else
                        Container(color: AppTheme.surfaceAlt),
                      if (product.image == null)
                        Center(child: Text(product.emoji, style: const TextStyle(fontSize: 42))),
                      if (product.hasDiscount)
                        Positioned(
                          top: 8, left: 8,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                            decoration: BoxDecoration(color: AppTheme.error, borderRadius: BorderRadius.circular(6)),
                            child: Text(
                              '-${(((product.oldPrice! - product.price) / product.oldPrice!) * 100).round()}%',
                              style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800),
                            ),
                          ),
                        ),
                      if (!product.inStock)
                        Container(
                          color: Colors.white.withOpacity(0.75),
                          child: const Center(child: Text('غير متاح', style: TextStyle(fontWeight: FontWeight.w700, color: AppTheme.textSecondary, fontSize: 12))),
                        ),
                    ],
                  ),
                ),
              ),
              // Info
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(product.name,
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.textPrimary),
                        maxLines: 1, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 1),
                    Text(product.unit, style: const TextStyle(fontSize: 10, color: AppTheme.textSecondary)),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (product.hasDiscount)
                              Text('${product.oldPrice!.toStringAsFixed(0)} ج',
                                  style: const TextStyle(fontSize: 10, color: AppTheme.textHint, decoration: TextDecoration.lineThrough)),
                            Text('${product.price.toStringAsFixed(0)} ج',
                                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppTheme.primary)),
                          ],
                        ),
                        if (product.inStock)
                          if (qty == 0)
                            GestureDetector(
                              onTap: () => cart.addItem(CartItem(
                                id: itemId, name: product.name, price: product.price,
                                emoji: product.emoji, sourceType: 'supermarket',
                              )),
                              child: Container(
                                width: 30, height: 30,
                                decoration: BoxDecoration(
                                  color: AppTheme.primary, shape: BoxShape.circle,
                                  boxShadow: AppTheme.primaryShadow,
                                ),
                                child: const Icon(Icons.add, color: Colors.white, size: 18),
                              ),
                            )
                          else
                            QuantityControl(
                              quantity: qty, small: true,
                              onIncrement: () => cart.addItem(CartItem(
                                id: itemId, name: product.name, price: product.price,
                                emoji: product.emoji, sourceType: 'supermarket',
                              )),
                              onDecrement: () => cart.decrementItem(itemId),
                            ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ══════════════════════════════════════════════════════════
//  QUANTITY CONTROL
// ══════════════════════════════════════════════════════════
class QuantityControl extends StatelessWidget {
  final int quantity;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final bool small;

  const QuantityControl({
    super.key, required this.quantity, required this.onIncrement, required this.onDecrement, this.small = false,
  });

  @override
  Widget build(BuildContext context) {
    final size = small ? 26.0 : 30.0;
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _Btn(size: size, onTap: onDecrement, child: Icon(Icons.remove_rounded, size: size * 0.5, color: AppTheme.primary)),
        SizedBox(
          width: size + 4,
          child: Text('$quantity', textAlign: TextAlign.center,
              style: TextStyle(fontSize: small ? 13 : 15, fontWeight: FontWeight.w800, color: AppTheme.textPrimary)),
        ),
        _Btn(size: size, filled: true, onTap: onIncrement, child: Icon(Icons.add_rounded, size: size * 0.5, color: Colors.white)),
      ],
    );
  }
}

class _Btn extends StatelessWidget {
  final double size;
  final bool filled;
  final VoidCallback onTap;
  final Widget child;

  const _Btn({required this.size, this.filled = false, required this.onTap, required this.child});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size, height: size,
        decoration: BoxDecoration(
          color: filled ? AppTheme.primary : AppTheme.primary.withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        child: Center(child: child),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════
//  EMPTY STATE
// ══════════════════════════════════════════════════════════
class EmptyState extends StatelessWidget {
  final String emoji;
  final String title;
  final String subtitle;
  final String? buttonText;
  final VoidCallback? onButton;

  const EmptyState({super.key, required this.emoji, required this.title, required this.subtitle, this.buttonText, this.onButton});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 60)),
            const SizedBox(height: 16),
            Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppTheme.textPrimary), textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(subtitle, style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary, height: 1.5), textAlign: TextAlign.center),
            if (buttonText != null) ...[
              const SizedBox(height: 24),
              ElevatedButton(onPressed: onButton, child: Text(buttonText!)),
            ],
          ],
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════
//  CART FAB (bottom bar version)
// ══════════════════════════════════════════════════════════
class CartFab extends StatelessWidget {
  final VoidCallback onTap;

  const CartFab({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Consumer<CartProvider>(
      builder: (context, cart, _) {
        if (cart.isEmpty) return const SizedBox.shrink();
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: GestureDetector(
              onTap: onTap,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                decoration: BoxDecoration(
                  color: AppTheme.primary,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: AppTheme.primaryShadow,
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                      decoration: BoxDecoration(color: Colors.white.withOpacity(0.25), borderRadius: BorderRadius.circular(8)),
                      child: Text('${cart.itemCount}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13)),
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text('عرض السلة', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15), textAlign: TextAlign.center),
                    ),
                    Text('${cart.total.toStringAsFixed(0)} ج', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15)),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
