import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'app_theme.dart';
import 'models.dart';
import 'providers.dart';
import 'widgets.dart';
import 'cart_screen.dart';

class SupermarketCategoryScreen extends StatefulWidget {
  final SupermarketCategory category;

  const SupermarketCategoryScreen({super.key, required this.category});

  @override
  State<SupermarketCategoryScreen> createState() => _SupermarketCategoryScreenState();
}

class _SupermarketCategoryScreenState extends State<SupermarketCategoryScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: widget.category.subcategories.length,
      vsync: this,
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final category = widget.category;

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: Text(category.name),
        backgroundColor: AppTheme.surface,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(
            48 + (category.subcategories.length > 1 ? 46 : 0),
          ),
          child: Column(
            children: [
              // Search
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: TextField(
                  onChanged: (v) => setState(() => _searchQuery = v),
                  decoration: InputDecoration(
                    hintText: 'ابحث في ${category.name}...',
                    prefixIcon: const Icon(Icons.search_rounded, color: AppTheme.primary),
                    contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                    isDense: true,
                  ),
                ),
              ),
              // Subcategory tabs (only if more than one)
              if (category.subcategories.length > 1)
                TabBar(
                  controller: _tabController,
                  isScrollable: true,
                  tabAlignment: TabAlignment.start,
                  tabs: category.subcategories
                      .map((s) => Tab(text: s.name))
                      .toList(),
                  labelColor: AppTheme.primary,
                  unselectedLabelColor: AppTheme.textSecondary,
                  indicatorColor: AppTheme.primary,
                  indicatorWeight: 2.5,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  labelPadding: const EdgeInsets.symmetric(horizontal: 12),
                ),
            ],
          ),
        ),
      ),
      body: category.subcategories.length > 1
          ? TabBarView(
              controller: _tabController,
              children: category.subcategories.map((sub) {
                return _ProductGrid(
                  subcategory: sub,
                  categoryId: category.id,
                  searchQuery: _searchQuery,
                );
              }).toList(),
            )
          : _ProductGrid(
              subcategory: category.subcategories.first,
              categoryId: category.id,
              searchQuery: _searchQuery,
            ),

      // Cart bottom bar
      bottomNavigationBar: cart.isEmpty
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: GestureDetector(
                  onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const CartScreen())),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                    decoration: BoxDecoration(
                      color: widget.category.color,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                            color: widget.category.color.withOpacity(0.4),
                            blurRadius: 16,
                            offset: const Offset(0, 6))
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 3),
                          decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.3),
                              borderRadius: BorderRadius.circular(8)),
                          child: Text('${cart.itemCount}',
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold)),
                        ),
                        const Expanded(
                          child: Text('عرض السلة',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16),
                              textAlign: TextAlign.center),
                        ),
                        Text('${cart.total.toStringAsFixed(0)} ج',
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}

class _ProductGrid extends StatelessWidget {
  final SupermarketSubcategory subcategory;
  final String categoryId;
  final String searchQuery;

  const _ProductGrid({
    required this.subcategory,
    required this.categoryId,
    required this.searchQuery,
  });

  @override
  Widget build(BuildContext context) {
    final products = searchQuery.isEmpty
        ? subcategory.products
        : subcategory.products
            .where((p) => p.name.toLowerCase().contains(searchQuery.toLowerCase()))
            .toList();

    if (products.isEmpty) {
      return const EmptyState(
        emoji: '🔍',
        title: 'مش لاقي منتجات',
        subtitle: 'جرب تبحث بكلمة تانية',
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.72,
      ),
      itemCount: products.length,
      itemBuilder: (context, i) {
        return ProductCard(
          product: products[i],
          categoryId: categoryId,
        );
      },
    );
  }
}
