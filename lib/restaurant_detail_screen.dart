import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'app_theme.dart';
import 'models.dart';
import 'providers.dart';
import 'widgets.dart';
import 'cart_screen.dart';
import 'api_service.dart';
import 'restaurant_ratings_screen.dart';

class RestaurantDetailScreen extends StatefulWidget {
  final String restaurantId;
  final Restaurant? restaurant;
  const RestaurantDetailScreen({super.key, required this.restaurantId, this.restaurant});

  @override
  State<RestaurantDetailScreen> createState() => _RestaurantDetailScreenState();
}

class _RestaurantDetailScreenState extends State<RestaurantDetailScreen> with TickerProviderStateMixin {
  TabController? _tabCtrl;
  final ApiService _api = ApiService();
  late Future<Restaurant> _future;
  bool _isFavorite = false;
  String? _favoriteId;
  final TextEditingController _searchCtrl = TextEditingController();
  String _searchQuery = '';

  Color _brandFor(Restaurant r) {
    try { return Color(int.parse(r.bgColor.replaceFirst('#', '0xFF'))); }
    catch (_) { return AppTheme.primary; }
  }

  @override
  void initState() {
    super.initState();
    _future = _api.fetchRestaurantDetail(widget.restaurantId);
    _loadFavorite();
  }

  Future<void> _loadFavorite() async {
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

  Future<void> _toggleFavorite() async {
    final token = context.read<AuthProvider>().token;
    if (token == null) return;
    try {
      if (_isFavorite && _favoriteId != null) {
        await _api.removeFavorite(token, _favoriteId!);
        setState(() {
          _isFavorite = false;
          _favoriteId = null;
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('تم حذف المطعم من المفضلة')),
          );
        }
      } else {
        final res = await _api.addFavorite(token, widget.restaurantId);
        final fav = res['data'] as Map<String, dynamic>?;
        setState(() {
          _isFavorite = true;
          _favoriteId = fav?['id']?.toString();
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('تم إضافة المطعم للمفضلة')),
          );
        }
      }
    } catch (_) {}
  }

  @override
  void dispose() { _tabCtrl?.dispose(); _searchCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Restaurant>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        if (snapshot.hasError) {
          return const Scaffold(body: Center(child: Text('حصل خطأ في تحميل بيانات المطعم')));
        }
        final r = snapshot.data!;
        final brand = _brandFor(r);

        if (_tabCtrl == null || _tabCtrl!.length != r.categories.length) {
          _tabCtrl?.dispose();
          _tabCtrl = TabController(length: r.categories.length, vsync: this);
        }

        return Scaffold(
          backgroundColor: AppTheme.background,
          body: NestedScrollView(
            headerSliverBuilder: (ctx, scrolled) => [

          // ── Hero image bar ─────────────────────────────────────────
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            backgroundColor: brand,
            iconTheme: const IconThemeData(color: Colors.white),
            actions: [
              GestureDetector(
                onTap: _toggleFavorite,
                child: Container(
                  margin: const EdgeInsets.only(left: 12),
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(color: Colors.white.withOpacity(0.25), shape: BoxShape.circle),
                  child: Icon(_isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded, color: Colors.white, size: 20),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  // Gradient BG
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [brand, brand.withOpacity(0.6)],
                        begin: Alignment.topLeft, end: Alignment.bottomRight,
                      ),
                    ),
                  ),
                  // Decorative circles
                  Positioned(right: -40, top: -40,
                    child: Container(width: 180, height: 180, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withOpacity(0.06)))),
                  Positioned(left: -20, bottom: 10,
                    child: Container(width: 100, height: 100, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withOpacity(0.06)))),
                  // Emoji
                  Center(child: Text(r.emoji, style: const TextStyle(fontSize: 90))),
                  // Bottom gradient
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter, end: Alignment.topCenter,
                          colors: [Colors.black.withOpacity(0.55), Colors.transparent],
                          stops: const [0.0, 0.5],
                        ),
                      ),
                    ),
                  ),
                  // Status overlay (closed)
                  if (!r.isOpen)
                    Container(
                      color: Colors.black.withOpacity(0.55),
                      child: const Center(child: Text('مغلق حالياً', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800))),
                    ),
                ],
              ),
            ),
          ),

          // ── Restaurant info card ──────────────────────────────────
          SliverToBoxAdapter(
            child: Container(
              color: AppTheme.surface,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Name + status
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(r.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: AppTheme.textPrimary, letterSpacing: -0.4)),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  const Icon(Icons.storefront_rounded, size: 13, color: AppTheme.textSecondary),
                                  const SizedBox(width: 4),
                                  Text(r.cuisine, style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary, fontWeight: FontWeight.w500)),
                                ],
                              ),
                              if (r.openTime != null || r.closeTime != null)
                                Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: Text(
                                    'مواعيد العمل: ${r.openTime ?? ''} - ${r.closeTime ?? ''}',
                                    style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: r.isOpen ? AppTheme.success.withOpacity(0.1) : AppTheme.error.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: r.isOpen ? AppTheme.success.withOpacity(0.3) : AppTheme.error.withOpacity(0.3)),
                          ),
                          child: Text(
                            r.isOpen ? '● مفتوح' : '● مغلق',
                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: r.isOpen ? AppTheme.success : AppTheme.error),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Stats row
                  GestureDetector(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => RestaurantRatingsScreen(restaurantId: r.id, restaurantName: r.name)),
                    ),
                    child: Container(
                      margin: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceAlt,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: IntrinsicHeight(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _StatItem(icon: Icons.star_rounded, value: '${r.rating}', label: '(${r.reviewCount}+)', iconColor: const Color(0xFFF9A825)),
                            VerticalDivider(color: AppTheme.divider, thickness: 1, width: 1),
                            _StatItem(icon: Icons.access_time_rounded, value: '${r.deliveryTime}', label: 'دقيقة', iconColor: AppTheme.primary),
                            VerticalDivider(color: AppTheme.divider, thickness: 1, width: 1),
                            _StatItem(icon: Icons.delivery_dining_rounded, value: r.deliveryFee == 0 ? 'مجاني' : '${r.deliveryFee.toStringAsFixed(0)} ج', label: 'توصيل', iconColor: AppTheme.success),
                            VerticalDivider(color: AppTheme.divider, thickness: 1, width: 1),
                            _StatItem(icon: Icons.shopping_bag_outlined, value: '${r.minimumOrder.toStringAsFixed(0)} ج', label: 'أدنى طلب', iconColor: AppTheme.textSecondary),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Tags
                  if (r.tags.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                      child: Wrap(
                        spacing: 6,
                        children: r.tags.map((t) => Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: brand.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: brand.withOpacity(0.2)),
                          ),
                          child: Text(t, style: TextStyle(fontSize: 11, color: brand, fontWeight: FontWeight.w700)),
                        )).toList(),
                      ),
                    ),
                ],
              ),
            ),
          ),

          // ── Search bar ────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Container(
              color: AppTheme.surface,
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
              child: TextField(
                controller: _searchCtrl,
                onChanged: (v) => setState(() => _searchQuery = v.trim()),
                decoration: InputDecoration(
                  hintText: 'ابحث في قائمة المطعم...',
                  prefixIcon: const Icon(Icons.search_rounded, color: AppTheme.primary),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () => setState(() {
                            _searchQuery = '';
                            _searchCtrl.clear();
                          }),
                        )
                      : null,
                  contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                  isDense: true,
                ),
              ),
            ),
          ),

          // ── Category tab bar ──────────────────────────────────────
          SliverPersistentHeader(
            pinned: true,
            delegate: _TabDelegate(
              Container(
                color: AppTheme.surface,
                child: Column(
                  children: [
                    TabBar(
                      controller: _tabCtrl!,
                      isScrollable: true,
                      tabAlignment: TabAlignment.start,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      labelPadding: const EdgeInsets.symmetric(horizontal: 14),
                      tabs: r.categories.map((c) => Tab(text: c.name)).toList(),
                    ),
                    const Divider(height: 0, thickness: 1),
                  ],
                ),
              ),
            ),
          ),
        ],

        body: TabBarView(
          controller: _tabCtrl!,
          children: r.categories.map((cat) {
            final items = _searchQuery.isEmpty
                ? cat.items
                : cat.items.where((i) => i.name.toLowerCase().contains(_searchQuery.toLowerCase())).toList();
            if (items.isEmpty) {
              return const EmptyState(
                emoji: '🔍',
                title: 'مش لاقي أصناف',
                subtitle: 'جرّب تبحث بكلمة تانية',
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.only(bottom: 120),
              itemCount: items.length,
              separatorBuilder: (_, __) => const Divider(height: 1, indent: 16, endIndent: 16),
              itemBuilder: (ctx, i) => MenuItemCard(item: items[i], restaurantId: r.id, restaurantName: r.name, deliveryTime: r.deliveryTime, isOpen: r.isOpen),
            );
          }).toList(),
        ),
      ),

      // ── Cart bar ─────────────────────────────────────────────────
      bottomNavigationBar: Consumer<CartProvider>(
        builder: (ctx, cart, _) {
          if (cart.isEmpty) return const SizedBox.shrink();
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: GestureDetector(
                onTap: () => Navigator.push(ctx, MaterialPageRoute(builder: (_) => const CartScreen())),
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
                        child: Text('${cart.itemCount}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
                      ),
                      const Expanded(child: Text('عرض السلة', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15), textAlign: TextAlign.center)),
                      Text('${cart.total.toStringAsFixed(0)} ج', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15)),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
      },
    );
  }
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color iconColor;

  const _StatItem({required this.icon, required this.value, required this.label, required this.iconColor});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, color: iconColor, size: 18),
        const SizedBox(height: 3),
        Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppTheme.textPrimary)),
        Text(label, style: const TextStyle(fontSize: 10, color: AppTheme.textSecondary)),
      ],
    );
  }
}

class _TabDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;
  _TabDelegate(this.child);

  @override
  Widget build(_, __, ___) => child;
  @override double get maxExtent => 50;
  @override double get minExtent => 50;
  @override bool shouldRebuild(_) => true;
}
