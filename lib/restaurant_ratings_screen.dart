import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'app_theme.dart';
import 'api_service.dart';
import 'providers.dart';

class RestaurantRatingsScreen extends StatefulWidget {
  final String restaurantId;
  final String restaurantName;
  const RestaurantRatingsScreen({super.key, required this.restaurantId, required this.restaurantName});

  @override
  State<RestaurantRatingsScreen> createState() => _RestaurantRatingsScreenState();
}

class _RestaurantRatingsScreenState extends State<RestaurantRatingsScreen> {
  bool _loading = true;
  List<Map<String, dynamic>> _ratings = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final auth = context.read<AuthProvider>();
    try {
      final res = await ApiService().fetchRestaurantRatings(widget.restaurantId, auth.token);
      setState(() {
        _ratings = List<Map<String, dynamic>>.from(res['data'] ?? []);
        _loading = false;
      });
    } catch (_) {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: Text('تقييمات ${widget.restaurantName}'),
        backgroundColor: AppTheme.surface,
        elevation: 0,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _ratings.isEmpty
              ? const Center(child: Text('لا توجد تقييمات بعد'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _ratings.length,
                  itemBuilder: (context, i) {
                    final r = _ratings[i];
                    return _RatingCard(
                      name: r['user']?.toString() ?? 'مستخدم',
                      rating: (r['rating'] as num?)?.toInt() ?? 0,
                      comment: r['comment']?.toString(),
                      createdAt: r['created_at']?.toString(),
                    );
                  },
                ),
    );
  }
}

class _RatingCard extends StatelessWidget {
  final String name;
  final int rating;
  final String? comment;
  final String? createdAt;

  const _RatingCard({required this.name, required this.rating, this.comment, this.createdAt});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.divider),
        boxShadow: AppTheme.subtleShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(color: AppTheme.primary.withOpacity(0.12), shape: BoxShape.circle),
                child: Center(child: Text(name.isNotEmpty ? name.substring(0, 1) : '👤')),
              ),
              const SizedBox(width: 10),
              Expanded(child: Text(name, style: const TextStyle(fontWeight: FontWeight.bold))),
              Row(
                children: List.generate(5, (i) => Icon(
                  i < rating ? Icons.star_rounded : Icons.star_outline_rounded,
                  size: 16,
                  color: const Color(0xFFF9A825),
                )),
              ),
            ],
          ),
          if (comment != null && comment!.trim().isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(comment!, style: const TextStyle(color: AppTheme.textSecondary)),
          ],
          if (createdAt != null) ...[
            const SizedBox(height: 6),
            Text(createdAt!, style: const TextStyle(fontSize: 11, color: AppTheme.textHint)),
          ],
        ],
      ),
    );
  }
}
