import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:provider/provider.dart';
import 'data/repositories/menu_repository.dart';
import 'data/repositories/order_repository.dart';
import 'data/services/fcm_service.dart';
import 'screens/splash_screen.dart';
import 'theme/app_colors.dart';

final FlutterLocalNotificationsPlugin notificationsPlugin =
    FlutterLocalNotificationsPlugin();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp()
        .timeout(const Duration(seconds: 5));
    await FcmService().init()
        .timeout(const Duration(seconds: 5));
    await FcmService().subscribeToKitchen()
        .timeout(const Duration(seconds: 5));
  } catch (_) {
    // Firebase недоступен — приложение продолжает работу без уведомлений
  }

  try {
    await notificationsPlugin.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
    );
  } catch (_) {}

  runApp(const RestoranttApp());
}

class RestoranttApp extends StatelessWidget {
  const RestoranttApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<MenuRepository>(create: (_) => MenuRepository()),
        Provider<OrderRepository>(create: (_) => OrderRepository()),
        Provider<FcmService>(create: (_) => FcmService()),
      ],
      child: MaterialApp(
        title: 'Restorantt',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: AppColors.background),
          useMaterial3: true,
        ),
        home: const SplashScreen(),
      ),
    );
  }
}
