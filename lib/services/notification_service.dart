// lib/services/notification_service.dart
import 'package:flutter/animation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    tz.initializeTimeZones();

    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings =
        InitializationSettings(android: initializationSettingsAndroid);

    await flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (details) {},
    );

    final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
        flutterLocalNotificationsPlugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >();

    if (androidImplementation != null) {
      await androidImplementation.requestNotificationsPermission();
    }
  }

  Future<void> requestPermissions() async {
    final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
        flutterLocalNotificationsPlugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >();

    if (androidImplementation != null) {
      await androidImplementation.requestNotificationsPermission();
    }
  }

  Future<void> showStickyNotification(
    Map<String, dynamic> vakitler,
    String title,
    String body,
  ) async {
    String bodyText =
        "🌙 İmsak : ${vakitler['Imsak']}   ☀️ Güneş : ${vakitler['Gunes']}\n"
        "🕛 Öğle  : ${vakitler['Ogle']}   🕒 İkindi: ${vakitler['Ikindi']}\n"
        "🌆 Akşam : ${vakitler['Aksam']}   🌌 Yatsı : ${vakitler['Yatsi']}";

    final BigTextStyleInformation bigTextStyleInformation =
        BigTextStyleInformation(
          bodyText,
          contentTitle: title,
          summaryText: 'Vakitler',
        );

    final AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
          'sticky_channel_id',
          'Vakitler Özeti',
          channelDescription: 'Namaz vakitlerini sürekli gösteren bildirim',
          importance: Importance.low,
          priority: Priority.low,
          ongoing: true,
          autoCancel: false,
          color: const Color(0xFF009688),
          styleInformation: bigTextStyleInformation,
        );

    final NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
    );

    await flutterLocalNotificationsPlugin.show(
      0,
      title,
      bodyText,
      platformChannelSpecifics,
    );
  }

  Future<void> schedulePrayerAlarm(
    int id,
    DateTime scheduledTime,
    String soundName,
    String title,
    String body,
  ) async {
    // Geçmişe alarm kurulmaz
    if (scheduledTime.isBefore(DateTime.now())) return;

    await flutterLocalNotificationsPlugin.zonedSchedule(
      id,
      title,
      body,
      tz.TZDateTime.from(scheduledTime, tz.local),
      NotificationDetails(
        android: AndroidNotificationDetails(
          'sunna_alarm_v2',
          'Ezan ve Hatırlatmalar',
          channelDescription: 'Ezan vakti ve öncesi uyarı sesleri',
          importance: Importance.max,
          priority: Priority.high,

          sound: RawResourceAndroidNotificationSound(soundName),
          playSound: true,

          audioAttributesUsage: AudioAttributesUsage.alarm,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  Future<void> cancelAll() async {
    await flutterLocalNotificationsPlugin.cancelAll();
  }
}
