import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:provider/provider.dart';
import 'directory_models.dart';
import 'providers.dart';
import 'api_service.dart';
import 'directory_store_ratings_screen.dart';

class DirectoryBusinessesScreen extends StatelessWidget {
  final String title;
  final String emoji;
  final List<DirectoryBusiness> businesses;
  final Color color;

  const DirectoryBusinessesScreen({
    super.key,
    required this.title,
    required this.emoji,
    required this.businesses,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            backgroundColor: Colors.white,
            elevation: 0,
            iconTheme: const IconThemeData(color: Color(0xFF1A1A1A)),
            title: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(emoji, style: const TextStyle(fontSize: 20)),
                const SizedBox(width: 8),
                Text('$title (v10)', style: GoogleFonts.cairo(color: const Color(0xFF1A1A1A), fontWeight: FontWeight.w800, fontSize: 17)),
              ],
            ),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(1),
              child: Container(height: 1, color: const Color(0xFFEAEAEA)),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
              child: Text('${businesses.length} نتيجة', style: GoogleFonts.cairo(fontSize: 13, color: const Color(0xFF757575), fontWeight: FontWeight.w600)),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 40),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (ctx, i) => _BusinessHCard(
                  business: businesses[i],
                  color: color,
                  onTap: () => Navigator.push(
                    ctx,
                    MaterialPageRoute(builder: (_) => DirectoryBusinessProfileScreen(business: businesses[i], color: color)),
                  ),
                ),
                childCount: businesses.length,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BusinessHCard extends StatelessWidget {
  final DirectoryBusiness business;
  final Color color;
  final VoidCallback onTap;

  const _BusinessHCard({required this.business, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.07), blurRadius: 14, offset: const Offset(0, 4)),
            BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 4, offset: const Offset(0, 1)),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Column(
            children: [
              Container(height: 3, decoration: BoxDecoration(gradient: LinearGradient(colors: [color, color.withOpacity(0.4)]))),
              Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Stack(
                      children: [
                        Container(
                          width: 70,
                          height: 70,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(colors: [color.withOpacity(0.12), color.withOpacity(0.04)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Center(child: Text(business.emoji, style: const TextStyle(fontSize: 34))),
                        ),
                        if (business.isVerified)
                          Positioned(
                            bottom: 2,
                            right: 2,
                            child: Container(
                              width: 18,
                              height: 18,
                              decoration: const BoxDecoration(color: Color(0xFF00A651), shape: BoxShape.circle),
                              child: const Center(child: Icon(Icons.check_rounded, color: Colors.white, size: 12)),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Text(business.name, style: GoogleFonts.cairo(fontSize: 15, fontWeight: FontWeight.w800, color: const Color(0xFF1A1A1A))),
                              ),
                              if (business.isFeatured)
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                                  decoration: BoxDecoration(color: const Color(0xFFF9A825).withOpacity(0.15), borderRadius: BorderRadius.circular(8)),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.star_rounded, color: Color(0xFFF9A825), size: 11),
                                      const SizedBox(width: 2),
                                      Text('مميز', style: GoogleFonts.cairo(fontSize: 10, color: const Color(0xFFF9A825), fontWeight: FontWeight.w700)),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(business.description, style: GoogleFonts.cairo(fontSize: 12, color: const Color(0xFF757575), height: 1.4), maxLines: 2, overflow: TextOverflow.ellipsis),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(Icons.location_on_outlined, size: 13, color: Color(0xFF757575)),
                              const SizedBox(width: 3),
                              Expanded(child: Text(business.address, style: GoogleFonts.cairo(fontSize: 11, color: const Color(0xFF757575)), maxLines: 1, overflow: TextOverflow.ellipsis)),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              const Icon(Icons.star_rounded, size: 14, color: Color(0xFFF9A825)),
                              const SizedBox(width: 3),
                              Text(
                                business.rating == null ? 'بدون تقييم' : '${business.rating!.toStringAsFixed(1)}',
                                style: GoogleFonts.cairo(fontSize: 11, color: const Color(0xFF757575), fontWeight: FontWeight.w700),
                              ),
                              if (business.reviewCount != null) ...[
                                const SizedBox(width: 4),
                                Text('(${business.reviewCount})', style: GoogleFonts.cairo(fontSize: 10, color: const Color(0xFF9E9E9E))),
                              ],
                              const Spacer(),
                              Text('عرض أكثر', style: GoogleFonts.cairo(fontSize: 11, color: color, fontWeight: FontWeight.w700)),
                              Icon(Icons.arrow_forward_ios_rounded, size: 11, color: color),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              _QuickBtn(icon: Icons.phone_rounded, label: 'اتصال', color: color, onTap: () => _launchPhone(business.phone)),
                              const SizedBox(width: 8),
                              _QuickBtn(icon: Icons.chat_rounded, label: 'واتساب', color: const Color(0xFF25D366), onTap: () => _launchWhatsApp(business.whatsapp)),
                              const Spacer(),
                            ],
                          ),
                        ],
                      ),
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

  void _launchPhone(String phone) async {
    if (phone.isEmpty) return;
    final uri = Uri.parse('tel:$phone');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      HapticFeedback.lightImpact();
    }
  }

  void _launchWhatsApp(String number) async {
    if (number.isEmpty) return;
    final uri = Uri.parse('https://wa.me/$number');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      HapticFeedback.lightImpact();
    }
  }
}

class _QuickBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickBtn({required this.icon, required this.label, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 13, color: color),
            const SizedBox(width: 4),
            Text(label, style: GoogleFonts.cairo(fontSize: 11, color: color, fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }
}

class DirectoryBusinessProfileScreen extends StatelessWidget {
  final DirectoryBusiness business;
  final Color color;

  const DirectoryBusinessProfileScreen({super.key, required this.business, required this.color});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            backgroundColor: color,
            iconTheme: const IconThemeData(color: Colors.white),
            actions: [
              IconButton(icon: const Icon(Icons.share_outlined, color: Colors.white), onPressed: () {}),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: [color, color.withOpacity(0.65)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                    ),
                  ),
                  Positioned(right: -40, top: -40, child: Container(width: 180, height: 180, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withOpacity(0.07)))),
                  Positioned(left: -20, bottom: -20, child: Container(width: 120, height: 120, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withOpacity(0.05)))),
                  Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 90,
                          height: 90,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white.withOpacity(0.3), width: 2),
                          ),
                          child: Center(child: Text(business.emoji, style: const TextStyle(fontSize: 46))),
                        ),
                        const SizedBox(height: 12),
                        if (business.isVerified)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFF00A651).withOpacity(0.25),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: Colors.white.withOpacity(0.3)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.verified_rounded, color: Colors.white, size: 13),
                                const SizedBox(width: 5),
                                Text('موثّق', style: GoogleFonts.cairo(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(begin: Alignment.bottomCenter, end: Alignment.topCenter, colors: [Colors.black.withOpacity(0.3), Colors.transparent], stops: const [0.0, 0.5]),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Column(
              children: [
                Container(
                  color: Colors.white,
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(business.name, style: GoogleFonts.cairo(fontSize: 22, fontWeight: FontWeight.w900, color: const Color(0xFF1A1A1A))),
                      const SizedBox(height: 6),
                      if (business.description.isNotEmpty)
                        Text(business.description, style: GoogleFonts.cairo(fontSize: 13, color: const Color(0xFF616161))),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _showRatingSheet(context, business),
                              icon: const Icon(Icons.star_outline_rounded),
                              label: const Text('قيّم المكان'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => DirectoryStoreRatingsScreen(storeId: business.id, storeName: business.name),
                                ),
                              ),
                              icon: const Icon(Icons.rate_review_outlined),
                              label: const Text('عرض التقييمات'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                _InfoSection(title: 'بيانات التواصل', children: [
                  _InfoRow(icon: Icons.phone_rounded, label: 'الهاتف', value: business.phone),
                  _InfoRow(icon: Icons.chat_rounded, label: 'واتساب', value: business.whatsapp),
                ]),
                const SizedBox(height: 12),
                _InfoSection(title: 'العنوان', children: [
                  _InfoRow(icon: Icons.location_on_outlined, label: 'العنوان', value: business.address),
                ]),
                const SizedBox(height: 12),
                _InfoSection(title: 'ساعات العمل', children: [
                  _InfoRow(icon: Icons.access_time_rounded, label: 'الساعات', value: business.workingHours ?? ''),
                ]),
                const SizedBox(height: 12),
                _InfoSection(title: 'التقييم', children: [
                  Row(
                    children: [
                      const Icon(Icons.star_rounded, size: 18, color: Color(0xFFF9A825)),
                      const SizedBox(width: 6),
                      Text(
                        business.rating == null ? 'بدون تقييم' : '${business.rating!.toStringAsFixed(1)}',
                        style: GoogleFonts.cairo(fontSize: 13, fontWeight: FontWeight.w700, color: const Color(0xFF1A1A1A)),
                      ),
                      if (business.reviewCount != null) ...[
                        const SizedBox(width: 6),
                        Text('(${business.reviewCount})', style: GoogleFonts.cairo(fontSize: 11, color: const Color(0xFF9E9E9E))),
                      ],
                      const Spacer(),
                      TextButton(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => DirectoryStoreRatingsScreen(storeId: business.id, storeName: business.name),
                          ),
                        ),
                        child: const Text('عرض التعليقات'),
                      ),
                    ],
                  ),
                ]),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 30),
                  child: Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _launchPhone(business.phone),
                          icon: const Icon(Icons.phone_rounded),
                          label: const Text('اتصال'),
                          style: ElevatedButton.styleFrom(backgroundColor: color, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 12), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _launchWhatsApp(business.whatsapp),
                          icon: const Icon(Icons.chat_rounded),
                          label: const Text('واتساب'),
                          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF25D366), foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 12), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showRatingSheet(BuildContext context, DirectoryBusiness business) {
    int rating = 5;
    final ctrl = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(18))),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('قيّم ${business.name}', style: GoogleFonts.cairo(fontSize: 16, fontWeight: FontWeight.w800)),
                const SizedBox(height: 10),
                StatefulBuilder(
                  builder: (_, setState) {
                    return Row(
                      children: List.generate(5, (i) {
                        final star = i + 1;
                        return IconButton(
                          onPressed: () => setState(() => rating = star),
                          icon: Icon(star <= rating ? Icons.star_rounded : Icons.star_outline_rounded, color: const Color(0xFFF9A825), size: 30),
                        );
                      }),
                    );
                  },
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: ctrl,
                  maxLines: 2,
                  decoration: const InputDecoration(hintText: 'ملاحظات (اختياري)'),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      final auth = context.read<AuthProvider>();
                      if (auth.token == null) {
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('سجل الدخول أولاً')));
                        return;
                      }
                      try {
                        await ApiService().rateDirectoryStore(
                          token: auth.token!,
                          storeId: business.id,
                          rating: rating,
                          comment: ctrl.text.trim().isEmpty ? null : ctrl.text.trim(),
                        );
                        if (!context.mounted) return;
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('شكراً لتقييمك!')));
                      } catch (e) {
                        if (!context.mounted) return;
                        final msg = e.toString().contains('يمكنك إعادة تقييم المكان بعد 5 أيام')
                            ? 'لا يمكنك إعادة تقييم نفس المكان إلا بعد 5 أيام'
                            : 'تعذر إرسال التقييم الآن';
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
                      }
                    },
                    child: const Text('إرسال التقييم'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _launchPhone(String phone) async {
    if (phone.isEmpty) return;
    final uri = Uri.parse('tel:$phone');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      HapticFeedback.lightImpact();
    }
  }

  void _launchWhatsApp(String number) async {
    if (number.isEmpty) return;
    final uri = Uri.parse('https://wa.me/$number');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      HapticFeedback.lightImpact();
    }
  }
}

class _InfoSection extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _InfoSection({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 12, offset: const Offset(0, 3))]),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: GoogleFonts.cairo(fontWeight: FontWeight.w800, fontSize: 14, color: const Color(0xFF1A1A1A))),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    if (value.trim().isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(color: const Color(0xFFF5F5F5), borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, size: 18, color: const Color(0xFF616161)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: GoogleFonts.cairo(fontSize: 11, color: const Color(0xFF9E9E9E))),
                Text(value, style: GoogleFonts.cairo(fontSize: 13, fontWeight: FontWeight.w700, color: const Color(0xFF1A1A1A))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
