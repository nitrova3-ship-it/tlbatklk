import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'app_theme.dart';
import 'providers.dart';
import 'api_service.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final auth = context.read<AuthProvider>();
      final token = auth.token;
      if (token != null) {
        final data = await ApiService().fetchNotifications(token);
        final items = data.map((e) => NotificationItem(
          id: e['id']?.toString(),
          title: e['title']?.toString() ?? '',
          body: e['body']?.toString() ?? '',
          seen: e['read_at'] != null,
          createdAt: DateTime.tryParse(e['created_at']?.toString() ?? ''),
        )).toList();
        context.read<NotificationsProvider>().setFromServer(items);
        context.read<NotificationsProvider>().markAllRead();
        try { await ApiService().markNotificationsRead(token); } catch (_) {}
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final notifications = context.watch<NotificationsProvider>();
    final list = notifications.items;

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('الإشعارات'),
        backgroundColor: AppTheme.surface,
        elevation: 0,
        actions: [
          if (list.isNotEmpty)
            TextButton(
              onPressed: () async {
                final auth = context.read<AuthProvider>();
                if (auth.token != null) {
                  await ApiService().clearNotifications(auth.token!);
                }
                notifications.clear();
              },
              child: const Text('مسح الكل', style: TextStyle(color: AppTheme.primary)),
            ),
        ],
      ),
      body: list.isEmpty
          ? const Center(child: Text('لا توجد إشعارات بعد'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: list.length,
              itemBuilder: (context, i) {
                final item = list[i];
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppTheme.divider),
                    boxShadow: AppTheme.subtleShadow,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: AppTheme.primary.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Center(child: Icon(Icons.notifications, size: 18, color: AppTheme.primary)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item.title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
                            const SizedBox(height: 2),
                            Text(item.body, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
