import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'app_theme.dart';
import 'providers.dart';
import 'widgets.dart';
import 'api_service.dart';
import 'models.dart';
import 'restaurants_screen.dart';
import 'supermarket_screen.dart';
import 'pharmacy_screen.dart';
import 'cart_screen.dart';
import 'restaurant_detail_screen.dart';
import 'login_screen.dart';
import 'profile_screen.dart';
import 'orders_screen.dart';
import 'directory_screen.dart';
import 'notifications_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final pages = [const _HomeBody(), const CartScreen(), const OrdersScreen(), const ProfileScreen()];

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: IndexedStack(index: _selectedIndex, children: pages),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppTheme.surface,
          border: Border(top: BorderSide(color: AppTheme.divider, width: 0.8)),
        ),
        child: SafeArea(
          top: false,
          child: BottomNavigationBar(
            currentIndex: _selectedIndex,
            onTap: (i) => setState(() => _selectedIndex = i),
            type: BottomNavigationBarType.fixed,
            elevation: 0,
            backgroundColor: Colors.transparent,
            items: [
              const BottomNavigationBarItem(icon: Icon(Icons.home_outlined), activeIcon: Icon(Icons.home_rounded), label: 'الرئيسية'),
              BottomNavigationBarItem(
                icon: Badge(isLabelVisible: cart.itemCount > 0, label: Text('${cart.itemCount}', style: const TextStyle(fontSize: 9)), child: const Icon(Icons.shopping_bag_outlined)),
                activeIcon: Badge(isLabelVisible: cart.itemCount > 0, label: Text('${cart.itemCount}', style: const TextStyle(fontSize: 9)), child: const Icon(Icons.shopping_bag_rounded)),
                label: 'سلتي',
              ),
              const BottomNavigationBarItem(icon: Icon(Icons.receipt_long_outlined), activeIcon: Icon(Icons.receipt_long_rounded), label: 'طلباتي'),
              const BottomNavigationBarItem(icon: Icon(Icons.person_outline_rounded), activeIcon: Icon(Icons.person_rounded), label: 'حسابي'),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
class _HomeBody extends StatefulWidget {
  const _HomeBody();
  @override
  State<_HomeBody> createState() => _HomeBodyState();
}

class _HomeData {
  final List<Activity> activities;
  final List<Restaurant> restaurants;
  final String? supermarketActivityId;
  final List<Map<String, dynamic>> sliders;
  final List<Map<String, dynamic>> marquees;

  _HomeData({required this.activities, required this.restaurants, this.supermarketActivityId, required this.sliders, required this.marquees});
}

class _HomeBodyState extends State<_HomeBody> {
  final PageController _bannerCtrl = PageController();
  int _bannerPage = 0;
  final ApiService _api = ApiService();
  late Future<_HomeData> _future;
  final TextEditingController _homeSearchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<_HomeData> _load() async {
    final activities = await _api.fetchActivities();
    final restaurantActivity = activities.where((a) => a.type == 'restaurant').cast<Activity?>().firstWhere((a) => a != null, orElse: () => null);
    final supermarketActivity = activities.where((a) => a.type == 'supermarket').cast<Activity?>().firstWhere((a) => a != null, orElse: () => null);
    final restaurants = await _api.fetchRestaurants(activityId: restaurantActivity?.id);
    final sliders = await _api.fetchSliders('home');
    final marquees = await _api.fetchSliders('marquee');
    return _HomeData(
      activities: activities,
      restaurants: restaurants,
      supermarketActivityId: supermarketActivity?.id,
      sliders: sliders,
      marquees: marquees,
    );
  }

  // search handled inline

  @override
  void dispose() { _bannerCtrl.dispose(); _homeSearchCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return FutureBuilder<_HomeData>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return const Center(child: Text('حصل خطأ في تحميل البيانات'));
        }
        final data = snapshot.data!;

        return Scaffold(
          backgroundColor: AppTheme.background,
          body: CustomScrollView(
            slivers: [

          // ── Sticky Header ──────────────────────────────────────────
          SliverAppBar(
            pinned: true,
            backgroundColor: AppTheme.surface,
            elevation: 0,
            toolbarHeight: 64,
            flexibleSpace: _AppHeader(auth: auth),
          ),

          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                // ── Search bar ──────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                  child: TextField(
                    controller: _homeSearchCtrl,
                    decoration: InputDecoration(
                      hintText: 'ابحث عن مطعم...',
                      prefixIcon: const Icon(Icons.search_rounded, color: AppTheme.textHint),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.arrow_forward_rounded, color: AppTheme.primary),
                        onPressed: () {
                          final q = _homeSearchCtrl.text.trim();
                          if (q.isEmpty) return;
                          Navigator.push(context, MaterialPageRoute(builder: (_) => RestaurantsScreen(initialQuery: q)));
                        },
                      ),
                      contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
                    ),
                    onSubmitted: (v) {
                      final q = v.trim();
                      if (q.isEmpty) return;
                      Navigator.push(context, MaterialPageRoute(builder: (_) => RestaurantsScreen(initialQuery: q)));
                    },
                  ),
                ),

                // ── Promo banners (paged) ────────────────────────────
                const SizedBox(height: 16),
                SizedBox(
                  height: 150,
                  child: PageView(
                    controller: _bannerCtrl,
                    onPageChanged: (p) => setState(() => _bannerPage = p),
                    children: data.sliders.isNotEmpty
                        ? data.sliders.map<Widget>((s) => _SliderBanner(item: s)).toList()
                        : const [_PromoBanner1(), _PromoBanner2(), _PromoBanner3()],
                  ),
                ),
                // Dots
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(data.sliders.isNotEmpty ? data.sliders.length : 3, (i) => AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    margin: const EdgeInsets.only(top: 8, left: 4),
                    width: _bannerPage == i ? 18 : 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: _bannerPage == i ? AppTheme.primary : AppTheme.divider,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  )),
                ),

                // ── Marquee ─────────────────────────────────────────
                const SizedBox(height: 10),
                if (data.marquees.isNotEmpty)
                  _MarqueeBar(items: data.marquees),

                // ── Main categories ──────────────────────────────────
                const SizedBox(height: 22),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Text('توصل إيه؟', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppTheme.textPrimary, letterSpacing: -0.3)),
                ),
                const SizedBox(height: 14),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(child: _MainCategoryCard(index: 0, emoji: '🍔', title: 'المطاعم', subtitle: '${data.restaurants.length}+ مطعم', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RestaurantsScreen())))),
                          const SizedBox(width: 10),
                          Expanded(child: _MainCategoryCard(index: 1, emoji: '🛒', title: 'سوبرماركت', subtitle: 'تسوق الآن', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => SupermarketScreen(activityId: data.supermarketActivityId))))),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(child: _MainCategoryCard(index: 2, emoji: '💊', title: 'صيدلية', subtitle: 'رفع روشتة', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PharmacyScreen())))),
                          const SizedBox(width: 10),
                          Expanded(child: _MainCategoryCard(index: 3, emoji: '📒', title: 'دليل أبيس', subtitle: 'أرقام المحلات', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DirectoryScreen())))),
                        ],
                      ),
                    ],
                  ),
                ),

                // ── Restaurants heading ──────────────────────────────
                const SizedBox(height: 22),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: SectionTitle(title: 'مطاعم مقترحة', action: 'عرض الكل', onAction: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RestaurantsScreen()))),
                ),
                const SizedBox(height: 14),
              ],
            ),
          ),

          // ── Restaurant list ──────────────────────────────────────────
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 90),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, i) {
                  final r = data.restaurants[i];
                  return RestaurantCard(restaurant: r, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => RestaurantDetailScreen(restaurantId: r.id, restaurant: r))));
                },
                childCount: data.restaurants.length,
              ),
            ),
          ),
        ],
      ),
    );
      },
    );
  }
}

// ─── App header ───────────────────────────────────────────
class _AppHeader extends StatelessWidget {
  final AuthProvider auth;
  const _AppHeader({required this.auth});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            // Location
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('أهلاً بيك', style: TextStyle(fontSize: 11, color: AppTheme.textSecondary, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 2),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.waving_hand_rounded, size: 14, color: AppTheme.primary),
                      const SizedBox(width: 4),
                      Text(
                        auth.isLoggedIn ? auth.currentUser!.name : 'ضيفنا الكريم',
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppTheme.textPrimary),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // Notification
            Consumer<NotificationsProvider>(
              builder: (context, notif, _) {
                return GestureDetector(
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NotificationsScreen())),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        width: 40, height: 40,
                        decoration: BoxDecoration(
                          color: AppTheme.surfaceAlt,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppTheme.divider),
                        ),
                        child: const Center(child: Icon(Icons.notifications_outlined, size: 20, color: AppTheme.textPrimary)),
                      ),
                      if (notif.count > 0)
                        Positioned(
                          right: -2,
                          top: -2,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppTheme.primary,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text('${notif.count}', style: const TextStyle(fontSize: 10, color: Colors.white, fontWeight: FontWeight.bold)),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(width: 8),
            // Avatar / login
            if (!auth.isLoggedIn)
              GestureDetector(
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginScreen())),
                child: Container(
                  width: 40, height: 40,
                  decoration: BoxDecoration(
                    color: AppTheme.primary.withOpacity(0.1),
                    shape: BoxShape.circle,
                    border: Border.all(color: AppTheme.primary.withOpacity(0.3)),
                  ),
                  child: const Center(child: Icon(Icons.person_outline_rounded, size: 20, color: AppTheme.primary)),
                ),
              )
            else
              Container(
                width: 40, height: 40,
                decoration: const BoxDecoration(color: AppTheme.primary, shape: BoxShape.circle),
                child: Center(
                  child: Text(
                    auth.currentUser!.name.substring(0, 1),
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ─── Main category card ───────────────────────────────────
class _MainCategoryCard extends StatelessWidget {
  final int index;
  final String emoji;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _MainCategoryCard({required this.index, required this.emoji, required this.title, required this.subtitle, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final gradients = AppTheme.categoryGradients;
    final grad = gradients[index % gradients.length];

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: grad, begin: Alignment.topLeft, end: Alignment.bottomRight),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: grad[0].withOpacity(0.35), blurRadius: 12, offset: const Offset(0, 5))],
        ),
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        child: Column(
          children: [
            // Icon circle
            Container(
              width: 52, height: 52,
              decoration: BoxDecoration(color: Colors.white.withOpacity(0.25), shape: BoxShape.circle),
              child: Center(child: Text(emoji, style: const TextStyle(fontSize: 26))),
            ),
            const SizedBox(height: 8),
            Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Colors.white)),
            const SizedBox(height: 2),
            Text(subtitle, style: TextStyle(fontSize: 10, color: Colors.white.withOpacity(0.8), fontWeight: FontWeight.w500), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

// ─── Filter chip ──────────────────────────────────────────
class _MarqueeBar extends StatefulWidget {
  final List<Map<String, dynamic>> items;
  const _MarqueeBar({required this.items});

  @override
  State<_MarqueeBar> createState() => _MarqueeBarState();
}

class _MarqueeBarState extends State<_MarqueeBar> {
  final ScrollController _ctrl = ScrollController();
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _timer = Timer.periodic(const Duration(milliseconds: 30), (_) {
        if (!_ctrl.hasClients) return;
        final max = _ctrl.position.maxScrollExtent;
        final next = _ctrl.offset + 1;
        _ctrl.jumpTo(next >= max ? 0 : next);
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.items.map((e) => e['title']?.toString() ?? '').where((e) => e.isNotEmpty).toList();
    if (items.isEmpty) return const SizedBox.shrink();
    final text = items.join('   •   ');
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.divider),
      ),
      child: SizedBox(
        height: 22,
        child: ListView(
          controller: _ctrl,
          scrollDirection: Axis.horizontal,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            Center(child: Text(text, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.textPrimary))),
            const SizedBox(width: 40),
            Center(child: Text(text, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.textPrimary))),
          ],
        ),
      ),
    );
  }
}

// ─── Promo banners
class _SliderBanner extends StatelessWidget {
  final Map<String, dynamic> item;
  const _SliderBanner({required this.item});

  @override
  Widget build(BuildContext context) {
    final image = item['image']?.toString();
    final title = item['title']?.toString();
    final subtitle = item['subtitle']?.toString();
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        image: image != null ? DecorationImage(image: NetworkImage(image), fit: BoxFit.cover) : null,
        color: AppTheme.surfaceAlt,
      ),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [Colors.black.withOpacity(0.45), Colors.transparent],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            if (title != null && title.isNotEmpty)
              Text(title, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
            if (subtitle != null && subtitle.isNotEmpty)
              Text(subtitle, style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 12, fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }
}

// ────────────────────────────────────────
class _PromoBanner1 extends StatelessWidget {
  const _PromoBanner1();
  @override
  Widget build(BuildContext context) => _Banner(
    gradient: const [Color(0xFFFF6000), Color(0xFFFF9A3C)],
    title: 'توصيل مجاني',
    subtitle: 'لأول 3 طلبات!',
    tag: '🎉 عرض خاص',
    emoji: '🛵',
  );
}
class _PromoBanner2 extends StatelessWidget {
  const _PromoBanner2();
  @override
  Widget build(BuildContext context) => _Banner(
    gradient: const [Color(0xFF5E35B1), Color(0xFF9575CD)],
    title: 'خصم 20%',
    subtitle: 'على طلبات السوبرماركت',
    tag: '🛒 سوبرماركت',
    emoji: '🛍️',
  );
}
class _PromoBanner3 extends StatelessWidget {
  const _PromoBanner3();
  @override
  Widget build(BuildContext context) => _Banner(
    gradient: const [Color(0xFF00897B), Color(0xFF4DB6AC)],
    title: 'رفع روشتتك',
    subtitle: 'والأدوية على بابك',
    tag: '💊 صيدلية',
    emoji: '🏥',
  );
}

class _Banner extends StatelessWidget {
  final List<Color> gradient;
  final String title;
  final String subtitle;
  final String tag;
  final String emoji;

  const _Banner({required this.gradient, required this.title, required this.subtitle, required this.tag, required this.emoji});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: gradient, begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Stack(
        children: [
          // BG circle deco
          Positioned(right: -15, top: -15,
            child: Container(width: 100, height: 100, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withOpacity(0.08)))),
          Positioned(right: 40, bottom: -20,
            child: Container(width: 70, height: 70, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withOpacity(0.06)))),
          Row(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                        decoration: BoxDecoration(color: Colors.white.withOpacity(0.22), borderRadius: BorderRadius.circular(12)),
                        child: Text(tag, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700)),
                      ),
                      const SizedBox(height: 8),
                      Text(title, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900, height: 1.1)),
                      const SizedBox(height: 2),
                      Text(subtitle, style: TextStyle(color: Colors.white.withOpacity(0.85), fontSize: 13, fontWeight: FontWeight.w500)),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 20),
                child: Text(emoji, style: const TextStyle(fontSize: 56)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
