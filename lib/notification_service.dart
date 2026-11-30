import 'dart:convert';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:latihan_firebase/notification_screen.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

class NotificationService {
  NotificationService._();

  static final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  static final FlutterLocalNotificationsPlugin _localNotif =
      FlutterLocalNotificationsPlugin();

  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    "high_importance_channel",
    "Notifikasi Penting",
    description: "Channel firebase dari firebase cloud messaging",
    importance: Importance.max,
  );

  static Future<void> init() async {
    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    debugPrint("[FCM] status izin: ${settings.authorizationStatus}");

    const androidInit = AndroidInitializationSettings("@mipmap/ic_launcher");
    await _localNotif.initialize(
      settings: const InitializationSettings(android: androidInit),

      onDidReceiveNotificationResponse: (NotificationResponse response) {
        if (response.payload != null) {
          _openDetail(jsonDecode(response.payload!) as Map<String, dynamic>);
        }
      },
    );
    await _localNotif
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(_channel);

    try {
      // ignore: deprecated_member_use
      final token = await _messaging.getToken();

      debugPrint("[FCM] TOKEN: $token");
    } catch (e) {
      debugPrint("[FCM] Gagal Mengambil token: $e");
    }

    // ignore: deprecated_member_use
    _messaging.onTokenRefresh.listen((newToken) {
      debugPrint("[FCM] TOKEN BARU: $newToken");
    });
  }

  static void _openDetail(Map<String, dynamic> data) {
    void push() {
      navigatorKey.currentState?.push(
        MaterialPageRoute(builder: (_) => MyNotificationScreen(data: data)),
      );
    }
  }
}
