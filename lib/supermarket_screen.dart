import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'app_theme.dart';
import 'models.dart';
import 'providers.dart';
import 'widgets.dart';
import 'supermarket_category_screen.dart';
import 'cart_screen.dart';
import 'supermarket_custom_order_screen.dart';
import 'api_service.dart';

class _SuperData {
  final List<SupermarketCategory> categories;
  final List<Map<String, dynamic>> sliders;
  _SuperData({required this.categories, required this.sliders});
}

class SupermarketScreen extends StatelessWidget {
  final String? activityId;
  const SupermarketScreen({super.key, this.activityId});

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final api = ApiService();

    Future<_SuperData> load() async {
      String? id = activityId;
      if (id == null) {
        final activities = await api.fetchActivities();
        id = activities.firstWhere((a) => a.type == 'supermarket', orElse: () => Activity(id: '', type: '', name: '')).id;
      }
      if (id == null || id.isEmpty) return _SuperData(categories: [], sliders: []);
      final categories = await api.fetchSupermarketCategories(id);
      final sliders = await api.fetchSliders('supermarket');
      return _SuperData(categories: categories, sliders: sliders);
    }

    return FutureBuilder<_SuperData>(
      future: load(),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        if (snapshot.hasError) {
          return const Scaffold(body: Center(child: Text('حصل خطأ في تحميل السوبرماركت')));
        }
        final data = snapshot.data!;
        final categories = data.categories;

        return Scaffold(
          backgroundColor: AppTheme.background,
          body: CustomScrollView(
            slivers: [
          // ── App bar ──────────────────────────────────────────────
          SliverAppBar(
            pinned: true,
            backgroundColor: AppTheme.surface,
            elevation: 0,
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(color: AppTheme.purple.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                  child: const Text('🛒', style: TextStyle(fontSize: 18)),
                ),
                const SizedBox(width: 10),
                const Text('سوبرماركت', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
              ],
            ),
            actions: [
              if (!cart.isEmpty)
                GestureDetector(
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CartScreen())),
                  child: Container(
                    margin: const EdgeInsets.only(left: 16, top: 10, bottom: 10),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(color: AppTheme.primary, borderRadius: BorderRadius.circular(20)),
                    child: Row(
                      children: [
                        const Icon(Icons.shopping_bag_outlined, color: Colors.white, size: 14),
                        const SizedBox(width: 5),
                        Text('${cart.itemCount}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13)),
                      ],
                    ),
                  ),
                ),
            ],
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(56),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                child: TextField(
                  decoration: const InputDecoration(
                    hintText: 'ابحث عن منتج...',
                    prefixIcon: Icon(Icons.search_rounded, color: AppTheme.textHint, size: 20),
                    isDense: true,
                  ),
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Slider banner
                if (data.sliders.isNotEmpty)
                  SizedBox(
                    height: 110,
                    child: PageView(
                      children: data.sliders.map<Widget>((s) => _SliderBanner(item: s)).toList(),
                    ),
                  )
                else
                  Container(
                    margin: const EdgeInsets.all(16),
                    height: 110,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [Color(0xFF5E35B1), Color(0xFF9575CD)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Stack(
                      children: [
                        Positioned(right: -15, top: -15,
                          child: Container(width: 110, height: 110, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withOpacity(0.07)))),
                        Row(
                          children: [
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.all(18),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                      decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(12)),
                                      child: const Text('🛒 سوبرماركت', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700)),
                                    ),
                                    const SizedBox(height: 6),
                                    const Text('كل احتياجاتك\nفي 30 دقيقة!',
                                        style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w900, height: 1.25)),
                                  ],
                                ),
                              ),
                            ),
                            const Padding(padding: EdgeInsets.only(left: 20), child: Text('🛍️', style: TextStyle(fontSize: 52))),
                          ],
                        ),
                      ],
                    ),
                  ),

                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
                  child: ElevatedButton.icon(
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SupermarketCustomOrderScreen())),
                    icon: const Icon(Icons.edit_note_rounded),
                    label: const Text('اكتب طلبك'),
                  ),
                ),

                // Categories heading
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                  child: SectionTitle(title: 'تسوق حسب القسم', action: null),
                ),
              ],
            ),
          ),

          // ── Category grid ─────────────────────────────────────────
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 0.88,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, i) {
                  final cat = categories[i];
                  final color = AppTheme.supermarketColors[i % AppTheme.supermarketColors.length];
                  return _SuperCategoryCard(category: cat, color: color,
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => SupermarketCategoryScreen(category: cat))));
                },
                childCount: categories.length,
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: cart.isEmpty ? null : CartFab(onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CartScreen()))),
    );
      },
    );
  }
}

class _SuperCategoryCard extends StatelessWidget {
  final SupermarketCategory category;
  final Color color;
  final VoidCallback onTap;

  const _SuperCategoryCard({required this.category, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: AppTheme.cardShadow,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 62, height: 62,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [color.withOpacity(0.15), color.withOpacity(0.05)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                shape: BoxShape.circle,
              ),
              child: Center(child: Text(category.emoji, style: const TextStyle(fontSize: 30))),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(category.name,
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppTheme.textPrimary),
                  textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
            const SizedBox(height: 3),
            Text('${category.subcategories.length} أقسام',
                style: const TextStyle(fontSize: 10, color: AppTheme.textSecondary, fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }
}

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
        padding: const EdgeInsets.all(16),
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
              Text(title, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800)),
            if (subtitle != null && subtitle.isNotEmpty)
              Text(subtitle, style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 11)),
          ],
        ),
      ),
    );
  }
}
