import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'directory_models.dart';
import 'directory_subcategory_screen.dart';
import 'directory_businesses_screen.dart';
import 'api_service.dart';

class DirectoryScreen extends StatefulWidget {
  const DirectoryScreen({super.key});

  @override
  State<DirectoryScreen> createState() => _DirectoryScreenState();
}

class _DirectoryScreenState extends State<DirectoryScreen> {
  final ApiService _api = ApiService();
  String _search = '';
  final _searchCtrl = TextEditingController();
  bool _loading = true;
  List<DirectoryCategory> _categories = [];

  static const List<String> _emojis = ['🏪', '🍽️', '🏥', '🛠️', '🧰', '🏠', '🎓', '💇', '🧁', '🛍️'];
  static const List<String> _colors = ['#FF6000', '#00897B', '#6C63FF', '#00B894', '#F9A825', '#D63031', '#2D9CDB', '#8E44AD'];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final raw = await _api.fetchDirectoryCategories();
      if (!mounted) return;
      setState(() {
        _categories = _mapCategories(raw);
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  List<DirectoryCategory> _mapCategories(List<Map<String, dynamic>> raw) {
    return List.generate(raw.length, (i) {
      final c = raw[i];
      final id = c['id']?.toString() ?? i.toString();
      final name = c['name']?.toString() ?? '';
      final icon = c['icon']?.toString();
      final children = List<Map<String, dynamic>>.from(c['children'] ?? []);

      final bool hasSub = !(children.length == 1 && children.first['id']?.toString() == id);
      final subcategories = hasSub
          ? children.map((s) => DirectorySubcategory(
                id: s['id'].toString(),
                name: s['name']?.toString() ?? '',
                emoji: (s['icon']?.toString().isNotEmpty == true) ? s['icon'].toString() : '📁',
                businesses: const [],
              )).toList()
          : <DirectorySubcategory>[];

      return DirectoryCategory(
        id: id,
        name: name,
        emoji: (icon?.isNotEmpty == true) ? icon! : _emojis[i % _emojis.length],
        color: _colors[i % _colors.length],
        subcategories: subcategories,
        directBusinesses: const [],
      );
    });
  }

  List<DirectoryCategory> get _filtered {
    if (_search.isEmpty) return _categories;
    final q = _search.toLowerCase();
    return _categories.where((c) => c.name.toLowerCase().contains(q) || c.emoji.contains(q)).toList();
  }

  Color _parseColor(String hex) {
    try {
      return Color(int.parse(hex.replaceFirst('#', '0xFF')));
    } catch (_) {
      return const Color(0xFFFF6000);
    }
  }

  Future<void> _openCategory(BuildContext context, DirectoryCategory cat) async {
    if (cat.hasSubcategories) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => DirectorySubcategoryScreen(category: cat, api: _api)));
      return;
    }

    await _openBusinesses(context, cat.name, cat.emoji, cat.id, _parseColor(cat.color));
  }

  Future<void> _openBusinesses(BuildContext context, String title, String emoji, String categoryId, Color color) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );
    try {
      final stores = await _api.fetchDirectoryStores(categoryId);
      if (!context.mounted) return;
      Navigator.pop(context);
      final businesses = stores.map(_mapBusiness).toList();
      Navigator.push(context, MaterialPageRoute(builder: (_) => DirectoryBusinessesScreen(title: title, emoji: emoji, businesses: businesses, color: color)));
    } catch (_) {
      if (!context.mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تعذر تحميل المحلات')));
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
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : CustomScrollView(
              slivers: [
                SliverAppBar(
                  expandedHeight: 140,
                  pinned: true,
                  backgroundColor: const Color(0xFF1A1A1A),
                  elevation: 0,
                  flexibleSpace: FlexibleSpaceBar(
                    background: Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFF1A1A1A), Color(0xFF2D2D2D)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                      child: SafeArea(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFF6000).withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Text('🗂️', style: TextStyle(fontSize: 20)),
                              ),
                              const SizedBox(width: 12),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('الدليل', style: GoogleFonts.cairo(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900)),
                                  Text('اكتشف أفضل الأماكن والخدمات', style: GoogleFonts.cairo(color: Colors.white54, fontSize: 12)),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  bottom: PreferredSize(
                    preferredSize: const Size.fromHeight(52),
                    child: Container(
                      color: const Color(0xFF1A1A1A),
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                      child: _SearchBar(controller: _searchCtrl, onChanged: (v) => setState(() => _search = v)),
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
                    child: Text('تصفح الأقسام', style: GoogleFonts.cairo(fontSize: 16, fontWeight: FontWeight.w800, color: const Color(0xFF1A1A1A))),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 40),
                  sliver: SliverGrid(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 1.55,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (ctx, i) {
                        final cat = _filtered[i];
                        final color = _parseColor(cat.color);
                        return _CategoryCard(
                          category: cat,
                          color: color,
                          onTap: () => _openCategory(ctx, cat),
                        );
                      },
                      childCount: _filtered.length,
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  const _SearchBar({required this.controller, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      style: GoogleFonts.cairo(color: Colors.white),
      decoration: InputDecoration(
        hintText: 'ابحث عن قسم…',
        hintStyle: GoogleFonts.cairo(color: Colors.white54, fontSize: 12),
        prefixIcon: const Icon(Icons.search, color: Colors.white70),
        filled: true,
        fillColor: const Color(0xFF2B2B2B),
        contentPadding: const EdgeInsets.symmetric(vertical: 10),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  final DirectoryCategory category;
  final Color color;
  final VoidCallback onTap;

  const _CategoryCard({required this.category, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final count = category.hasSubcategories ? category.subcategories.length : category.directBusinesses.length;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            colors: [color.withOpacity(0.95), color.withOpacity(0.75)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [BoxShadow(color: color.withOpacity(0.25), blurRadius: 12, offset: const Offset(0, 6))],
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
                  Text(category.emoji, style: const TextStyle(fontSize: 28)),
                  const Spacer(),
                  Text(category.name, style: GoogleFonts.cairo(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 14)),
                  const SizedBox(height: 4),
                  Text('$count عناصر', style: GoogleFonts.cairo(color: Colors.white70, fontSize: 11)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
