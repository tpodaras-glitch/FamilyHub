import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'notification_router.dart';

class NotificationService {
  NotificationService({
    FirebaseMessaging? messaging,
    FirebaseFirestore? firestore,
    FlutterLocalNotificationsPlugin? localNotifications,
    NotificationRouter? router,
  })  : _messaging = messaging ?? FirebaseMessaging.instance,
        _firestore = firestore ?? FirebaseFirestore.instance,
        _localNotifications =
            localNotifications ?? FlutterLocalNotificationsPlugin(),
        _router = router ?? NotificationRouter();

  final FirebaseMessaging _messaging;
  final FirebaseFirestore _firestore;
  final FlutterLocalNotificationsPlugin _localNotifications;
  final NotificationRouter _router;

  static const AndroidNotificationChannel _sosChannel =
      AndroidNotificationChannel(
    'sos_alerts',
    'SOS Alerts',
    description: 'Emergency alerts from family members',
    importance: Importance.max,
    playSound: true,
    enableVibration: true,
  );

  static const AndroidNotificationChannel _familyChannel =
      AndroidNotificationChannel(
    'family_alerts',
    'Family Alerts',
    description: 'Arrival, departure, and family updates',
    importance: Importance.high,
    playSound: true,
    enableVibration: true,
  );

  NotificationRouter get router => _router;
  bool _initialized = false;
  String? _registeredUid;

  Future<void> initialize() async {
    if (_initialized) return;

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    await _localNotifications.initialize(
      const InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      ),
      onDidReceiveNotificationResponse: _onLocalNotificationTap,
    );

    final androidPlugin =
        _localNotifications.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    await androidPlugin?.createNotificationChannel(_sosChannel);
    await androidPlugin?.createNotificationChannel(_familyChannel);
    await androidPlugin?.requestNotificationsPermission();

    await _requestPermissions();

    FirebaseMessaging.onMessage.listen(_showForegroundNotification);
    FirebaseMessaging.onMessageOpenedApp.listen(_handleRemoteMessage);
    final initialMessage = await _messaging.getInitialMessage();
    if (initialMessage != null) {
      _handleRemoteMessage(initialMessage);
    }

    _initialized = true;
  }

  Future<void> registerMember(String uid) async {
    _registeredUid = uid;
    final token = await _messaging.getToken();
    if (token != null) {
      await _saveToken(uid, token);
    }

    _messaging.onTokenRefresh.listen((token) async {
      if (_registeredUid == uid) {
        await _saveToken(uid, token);
      }
    });
  }

  Future<void> unregisterMember(String uid) async {
    _registeredUid = null;
    await _firestore.collection('members').doc(uid).set(
      {'fcmToken': FieldValue.delete()},
      SetOptions(merge: true),
    );
    await _messaging.deleteToken();
  }

  Future<void> _requestPermissions() async {
    await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      criticalAlert: true,
    );
    await _messaging.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );
  }

  Future<void> _saveToken(String uid, String token) async {
    await _firestore.collection('members').doc(uid).set(
      {'fcmToken': token},
      SetOptions(merge: true),
    );
  }

  void _handleRemoteMessage(RemoteMessage message) {
    final type = message.data['type'];
    if (type == 'sos') {
      _router.navigateToTab(NotificationTab.alerts.tabIndex);
    } else if (type == 'arrival' || type == 'departure') {
      _router.navigateToTab(NotificationTab.alerts.tabIndex);
    }
  }

  void _onLocalNotificationTap(NotificationResponse response) {
    final payload = response.payload;
    if (payload == 'sos') {
      _router.navigateToTab(NotificationTab.alerts.tabIndex);
    } else if (payload == 'alert') {
      _router.navigateToTab(NotificationTab.alerts.tabIndex);
    }
  }

  Future<void> _showForegroundNotification(RemoteMessage message) async {
    final type = message.data['type'] ?? 'alert';
    final isSos = type == 'sos';
    final title = message.notification?.title ??
        (isSos ? 'SOS Alert' : 'FamilyHub');
    final body = message.notification?.body ?? 'New family alert';

    final androidDetails = AndroidNotificationDetails(
      isSos ? _sosChannel.id : _familyChannel.id,
      isSos ? _sosChannel.name : _familyChannel.name,
      channelDescription:
          isSos ? _sosChannel.description : _familyChannel.description,
      importance: isSos ? Importance.max : Importance.high,
      priority: isSos ? Priority.max : Priority.high,
      playSound: true,
      enableVibration: true,
      vibrationPattern: isSos
          ? Int64List.fromList([0, 500, 200, 500, 200, 500])
          : null,
      icon: '@mipmap/ic_launcher',
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      interruptionLevel: InterruptionLevel.timeSensitive,
    );

    await _localNotifications.show(
      message.hashCode,
      title,
      body,
      NotificationDetails(android: androidDetails, iOS: iosDetails),
      payload: isSos ? 'sos' : 'alert',
    );
  }
}
