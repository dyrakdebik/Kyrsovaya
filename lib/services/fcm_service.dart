import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

@pragma('vm:entry-point')
Future<void> _firebaseBackgroundHandler(RemoteMessage message) async {
  // Обработка уведомлений когда приложение закрыто
}

class FcmService {
  static final FcmService _instance = FcmService._internal();
  factory FcmService() => _instance;
  FcmService._internal();

  final _messaging = FirebaseMessaging.instance;
  final _localNotifications = FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    // Регистрируем обработчик фоновых сообщений
    FirebaseMessaging.onBackgroundMessage(_firebaseBackgroundHandler);

    // Запрашиваем разрешение на уведомления
    await _messaging.requestPermission(alert: true, sound: true, badge: true);

    // Настраиваем локальные уведомления для показа FCM в foreground
    const androidChannel = AndroidNotificationChannel(
      'fcm_orders_channel',
      'Заказы кухни',
      importance: Importance.max,
    );
    await _localNotifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(androidChannel);

    await _localNotifications.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
    );

    // Показываем уведомление когда приложение открыто (foreground)
    FirebaseMessaging.onMessage.listen((message) {
      final notification = message.notification;
      if (notification == null) return;
      _localNotifications.show(
        notification.hashCode,
        notification.title,
        notification.body,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'fcm_orders_channel',
            'Заказы кухни',
            importance: Importance.max,
            priority: Priority.high,
          ),
        ),
      );
    });
  }

  // Подписать устройство на топик (кухня подписывается на "kitchen")
  Future<void> subscribeToKitchen() async {
    await _messaging.subscribeToTopic('kitchen_orders');
  }

  // Отправить уведомление на кухню через локальные уведомления
  // (для отправки на другие устройства нужен сервер или Firebase Console)
  Future<void> sendOrderToKitchen(String table, String dishes, int total) async {
    await _localNotifications.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      'Новый заказ — $table',
      '$dishes • $total ₽',
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'fcm_orders_channel',
          'Заказы кухни',
          importance: Importance.max,
          priority: Priority.high,
        ),
      ),
    );
  }

  // Получить FCM токен устройства
  Future<String?> getToken() async {
    return await _messaging.getToken();
  }
}
