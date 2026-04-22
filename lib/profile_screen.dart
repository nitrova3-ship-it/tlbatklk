import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'app_theme.dart';
import 'providers.dart';
import 'login_screen.dart';
import 'edit_profile_screen.dart';
import 'favorites_screen.dart';
import 'addresses_screen.dart';
import 'payment_methods_screen.dart';
import 'orders_screen.dart';
// support chat removed

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('حسابي (v9)'),
        backgroundColor: AppTheme.surface,
        elevation: 0,
        automaticallyImplyLeading: false,
      ),
      body: auth.isLoggedIn ? _LoggedInView(user: auth.currentUser!) : const _GuestView(),
    );
  }
}

class _LoggedInView extends StatelessWidget {
  final user;

  const _LoggedInView({required this.user});

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthProvider>();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        // Header card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.divider),
            boxShadow: AppTheme.subtleShadow,
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: AppTheme.primary,
                child: Text(
                  user.name.substring(0, 1),
                  style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(user.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
                    const SizedBox(height: 4),
                    Text(user.phone, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
                    Text(user.email, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 14),

        // support chat removed

        _SectionCard(
          title: 'حسابي',
          items: [
            _MenuItem(icon: Icons.person_outline_rounded, label: 'تعديل البيانات', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const EditProfileScreen()))),
            _MenuItem(icon: Icons.location_on_outlined, label: 'عناويني', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddressesScreen()))),
            _MenuItem(icon: Icons.payment_outlined, label: 'طرق الدفع', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PaymentMethodsScreen()))),
          ],
        ),

        const SizedBox(height: 12),

        _SectionCard(
          title: 'الطلبات',
          items: [
            _MenuItem(icon: Icons.receipt_long_outlined, label: 'سجل الطلبات', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const OrdersScreen()))),
            _MenuItem(icon: Icons.favorite_outline_rounded, label: 'المفضلة', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const FavoritesScreen()))),
          ],
        ),

        const SizedBox(height: 12),

        _SectionCard(
          title: 'الدعم',
          items: [
            _MenuItem(icon: Icons.star_outline_rounded, label: 'قيّم التطبيق', onTap: () {}),
          ],
        ),

        const SizedBox(height: 16),

        OutlinedButton.icon(
          onPressed: () => auth.logout(),
          icon: const Icon(Icons.logout_rounded, color: AppTheme.error),
          label: const Text('تسجيل الخروج', style: TextStyle(color: AppTheme.error)),
          style: OutlinedButton.styleFrom(side: const BorderSide(color: AppTheme.error)),
        ),
      ],
    );
  }
}

class _GuestView extends StatelessWidget {
  const _GuestView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(color: AppTheme.primary.withOpacity(0.1), shape: BoxShape.circle),
              child: const Center(child: Text('👤', style: TextStyle(fontSize: 42))),
            ),
            const SizedBox(height: 20),
            const Text('مش مسجل دخول', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
            const SizedBox(height: 8),
            const Text('سجل دخولك عشان تشوف حسابك وطلباتك', style: TextStyle(color: AppTheme.textSecondary), textAlign: TextAlign.center),
            const SizedBox(height: 28),
            ElevatedButton(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginScreen())),
              child: const Text('تسجيل الدخول'),
            ),
            // support chat removed
          ],
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final List<_MenuItem> items;

  const _SectionCard({required this.title, required this.items});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.divider),
        boxShadow: AppTheme.subtleShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
            child: Text(title, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary, fontWeight: FontWeight.w600)),
          ),
          ...items,
        ],
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;

  const _MenuItem({required this.icon, required this.label, required this.onTap, this.color});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: color ?? AppTheme.primary, size: 22),
      title: Text(label, style: TextStyle(fontSize: 14, color: color ?? AppTheme.textPrimary)),
      trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppTheme.textSecondary),
      onTap: onTap,
      dense: true,
    );
  }
}
