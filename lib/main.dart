import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'app_theme.dart';
import 'providers.dart';
import 'splash_screen.dart';
import 'notifications_screen.dart';

final FlutterLocalNotificationsPlugin _localNotifications = FlutterLocalNotificationsPlugin();
final GlobalKey<NavigatorState> navKey = GlobalKey<NavigatorState>();

Future<void> _initLocalNotifications() async {
  const android = AndroidInitializationSettings('@mipmap/ic_launcher');
  const settings = InitializationSettings(android: android);
  await _localNotifications.initialize(settings);
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await _initLocalNotifications();

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.white,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  runApp(const QuickDeliverApp());
}

void _openNotifications() {
  navKey.currentState?.push(
    MaterialPageRoute(builder: (_) => const NotificationsScreen()),
  );
}

class QuickDeliverApp extends StatelessWidget {
  const QuickDeliverApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) {
          final auth = AuthProvider();
          auth.loadFromPrefs();
          return auth;
        }),
        ChangeNotifierProvider(create: (_) {
          final cart = CartProvider();
          cart.loadFromPrefs();
          return cart;
        }),
        ChangeNotifierProvider(create: (_) => NotificationsProvider()),
      ],
      child: MaterialApp(
        title: 'QuickDeliver',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        navigatorKey: navKey,
        home: const _NotificationInitializer(child: SplashScreen()),
        builder: (context, child) {
          return Directionality(
            textDirection: TextDirection.rtl,
            child: child!,
          );
        },
      ),
    );
  }
}

class _NotificationInitializer extends StatefulWidget {
  final Widget child;
  const _NotificationInitializer({required this.child});

  @override
  State<_NotificationInitializer> createState() => _NotificationInitializerState();
}

class _NotificationInitializerState extends State<_NotificationInitializer> {
  @override
  void initState() {
    super.initState();
    _setup();
  }

  Future<void> _setup() async {
    if (Platform.isIOS) {
      return;
    }

    _openNotifications();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
