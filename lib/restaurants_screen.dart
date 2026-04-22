import 'package:flutter/material.dart';
import 'app_theme.dart';
import 'models.dart';
import 'widgets.dart';
import 'restaurant_detail_screen.dart';
import 'api_service.dart';

class RestaurantsScreen extends StatefulWidget {
  final String? initialQuery;
  const RestaurantsScreen({super.key, this.initialQuery});

  @override
  State<RestaurantsScreen> createState() => _RestaurantsScreenState();
}

class _RestaurantsScreenState extends State<RestaurantsScreen> {
  String _selectedFilter = 'الكل';
  String _searchQuery = '';
  final _searchCtrl = TextEditingController();
  final ApiService _api = ApiService();
  late Future<Map<String, dynamic>> _future;

  final List<String> _filters = ['الكل', '⭐ الأعلى تقييماً', '⚡ الأسرع', '🆓 توصيل مجاني', '🔥 شعبي'];

  @override
  void initState() {
    super.initState();
    _searchQuery = widget.initialQuery ?? '';
    _searchCtrl.text = _searchQuery;
    _future = _load();
  }

  List<Restaurant> _filtered(List<Restaurant> list) {
    var filtered = list;
    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      filtered = filtered.where((r) {
        final name = r.name.toLowerCase();
        final cuisine = r.cuisine.toLowerCase();
        final address = (r.address ?? '').toLowerCase();
        return name.contains(q) || cuisine.contains(q) || address.contains(q);
      }).toList();
    }
    if (_selectedFilter == '⭐ الأعلى تقييماً') {
      filtered = [...filtered]..sort((a, b) => b.rating.compareTo(a.rating));
    } else if (_selectedFilter == '⚡ الأسرع') {
      filtered = [...filtered]..sort((a, b) => a.deliveryTime.compareTo(b.deliveryTime));
    } else if (_selectedFilter == '🆓 توصيل مجاني') {
      filtered = filtered.where((r) => r.deliveryFee == 0).toList();
    }
    return filtered;
  }


  Future<Map<String, dynamic>> _load() async {
    final list = await _api.fetchRestaurants();
    final sliders = await _api.fetchSliders('restaurants');
    return {'restaurants': list, 'sliders': sliders};
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('المطاعم'),
        backgroundColor: AppTheme.surface,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (v) => setState(() => _searchQuery = v),
              decoration: InputDecoration(
                hintText: 'ابحث عن مطعم...',
                prefixIcon: const Icon(Icons.search_rounded, color: AppTheme.primary),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(icon: const Icon(Icons.clear), onPressed: () => setState(() { _searchQuery = ''; _searchCtrl.clear(); }))
                    : null,
                contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
              ),
            ),
          ),
        ),
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return const Center(child: Text('حصل خطأ في تحميل المطاعم'));
          }
          final data = (snapshot.data ?? {}) as Map<String, dynamic>;
          final list = List<Restaurant>.from(data['restaurants'] ?? []);
          final sliders = List<Map<String, dynamic>>.from(data['sliders'] ?? []);
          final filtered = _filtered(list);

          return Column(
            children: [
              if (sliders.isNotEmpty)
                SizedBox(
                  height: 120,
                  child: PageView(
                    children: sliders.map<Widget>((s) => _SliderBanner(item: s)).toList(),
                  ),
                ),
              const SizedBox(height: 8),
              // Filter chips
              SizedBox(
                height: 48,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  itemCount: _filters.length,
                  itemBuilder: (context, i) {
                    final filter = _filters[i];
                    final selected = _selectedFilter == filter;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedFilter = filter),
                      child: Container(
                        margin: const EdgeInsets.only(left: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                        decoration: BoxDecoration(
                          color: selected ? AppTheme.primary : AppTheme.surface,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: selected ? AppTheme.primary : AppTheme.divider),
                        ),
                        child: Text(
                          filter,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: selected ? Colors.white : AppTheme.textSecondary,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              // Count
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: Row(
                  children: [
                    Text(
                      '${filtered.length} مطعم',
                      style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),

              // List
              Expanded(
                child: filtered.isEmpty
                    ? const EmptyState(
                        emoji: '🔍',
                        title: 'مش لاقي نتائج',
                        subtitle: 'جرب تبحث بكلمة تانية',
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                        itemCount: filtered.length,
                        itemBuilder: (context, i) {
                          final r = filtered[i];
                          return RestaurantCard(
                            restaurant: r,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => RestaurantDetailScreen(restaurantId: r.id, restaurant: r)),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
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
        borderRadius: BorderRadius.circular(16),
        image: image != null ? DecorationImage(image: NetworkImage(image), fit: BoxFit.cover) : null,
        color: AppTheme.surfaceAlt,
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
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
