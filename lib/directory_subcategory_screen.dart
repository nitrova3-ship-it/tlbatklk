import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'directory_models.dart';
import 'directory_businesses_screen.dart';
import 'api_service.dart';

class DirectorySubcategoryScreen extends StatelessWidget {
  final DirectoryCategory category;
  final ApiService api;

  const DirectorySubcategoryScreen({super.key, required this.category, required this.api});

  Color get _color {
    try {
      return Color(int.parse(category.color.replaceFirst('#', '0xFF')));
    } catch (_) {
      return const Color(0xFFFF6000);
    }
  }

  DirectoryBusiness _mapBusiness(Map<String, dynamic> s) {
    return DirectoryBusiness(
      id: s['id']?.toString() ?? '',
      name: s['name']?.toString() ?? '',
      description: s['activity_description']?.toString() ?? '',
      emoji: '🏪',
      phone: s['phone']?.toString() ?? '',
      whatsapp: s['whatsapp']?.toString() ?? '',
      address: s['address']?.toString() ?? '',
      workingHours: s['working_hours']?.toString(),
      rating: (s['rating'] as num?)?.toDouble(),
      reviewCount: (s['rating_count'] as num?)?.toInt(),
    );
  }

  Future<void> _openBusinesses(BuildContext context, DirectorySubcategory sub) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );
    try {
      final stores = await api.fetchDirectoryStores(sub.id);
      if (!context.mounted) return;
      Navigator.pop(context);
      final businesses = stores.map(_mapBusiness).toList();
      Navigator.push(context, MaterialPageRoute(builder: (_) => DirectoryBusinessesScreen(title: sub.name, emoji: sub.emoji, businesses: businesses, color: _color)));
    } catch (_) {
      if (!context.mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تعذر تحميل المحلات')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            backgroundColor: _color,
            iconTheme: const IconThemeData(color: Colors.white),
            title: Text(category.name, style: GoogleFonts.cairo(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 17)),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [_color, _color.withOpacity(0.7)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Stack(
                  children: [
                    Positioned(
                      right: -30,
                      top: -30,
                      child: Container(width: 140, height: 140, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withOpacity(0.07))),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.55,
              ),
              delegate: SliverChildBuilderDelegate(
                (ctx, i) => _SubcategoryCard(
                  subcategory: category.subcategories[i],
                  color: _color,
                  onTap: () => _openBusinesses(ctx, category.subcategories[i]),
                ),
                childCount: category.subcategories.length,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SubcategoryCard extends StatelessWidget {
  final DirectorySubcategory subcategory;
  final Color color;
  final VoidCallback onTap;

  const _SubcategoryCard({required this.subcategory, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            colors: [color.withOpacity(0.9), color.withOpacity(0.65)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [BoxShadow(color: color.withOpacity(0.2), blurRadius: 12, offset: const Offset(0, 6))],
        ),
        child: Stack(
          children: [
            Positioned(
              right: -20,
              top: -20,
              child: Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withOpacity(0.12)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(subcategory.emoji, style: const TextStyle(fontSize: 28)),
                  const Spacer(),
                  Text(subcategory.name, style: GoogleFonts.cairo(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 14)),
                  const SizedBox(height: 4),
                  Text('عرض المحلات', style: GoogleFonts.cairo(color: Colors.white70, fontSize: 11)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
