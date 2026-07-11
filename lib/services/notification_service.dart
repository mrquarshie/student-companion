import 'dart:io';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:go_router/go_router.dart';

/// Handles all FCM and local notification logic.
/// - Students subscribe to course topics to receive pushes.
/// - Tapping a notification deep-links into /student/announcements.
/// - In-foreground messages are shown via flutter_local_notifications.
class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  /// Navigation key used to deep-link without a BuildContext.
  static GlobalKey<NavigatorState>? navigatorKey;

  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'edunotify_announcements',
    'Course Announcements',
    description: 'Notifications for course announcements from lecturers.',
    importance: Importance.high,
  );

  /// Call once at app startup (before runApp).
  Future<void> initialize() async {
    // Request permission (iOS / Android 13+)
    await _fcm.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    // Set up Android notification channel
    await _localNotifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(_channel);

    // Initialise local notifications with tap handler
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const darwinInit = DarwinInitializationSettings();
    await _localNotifications.initialize(
      const InitializationSettings(android: androidInit, iOS: darwinInit),
      onDidReceiveNotificationResponse: _onLocalNotificationTap,
    );

    // Foreground messages → show local notification
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

    // Background/terminated → notification tapped → deep-link
    FirebaseMessaging.onMessageOpenedApp.listen(_handleNotificationTap);

    // iOS – show alert even in foreground
    await _fcm.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );

    // App launched from a terminated state via notification tap
    final initialMessage = await _fcm.getInitialMessage();
    if (initialMessage != null) {
      // Delay so the router is ready
      await Future.delayed(const Duration(milliseconds: 500));
      _navigateToAnnouncements();
    }
  }

  /// Returns the FCM device token for this device.
  Future<String?> getToken() async {
    if (Platform.isIOS) {
      await _fcm.getAPNSToken();
    }
    return _fcm.getToken();
  }

  // ─── Topic subscriptions ──────────────────────────────────────────────────

  /// Subscribe to a course topic so FCM can target this device.
  Future<void> subscribeToCourse(String courseName) async {
    final topic = _topicName(courseName);
    await _fcm.subscribeToTopic(topic);
  }

  /// Unsubscribe when the student deselects a course.
  Future<void> unsubscribeFromCourse(String courseName) async {
    final topic = _topicName(courseName);
    await _fcm.unsubscribeFromTopic(topic);
  }

  /// Subscribe to a list of courses at once.
  Future<void> subscribeToAllCourses(List<String> courses) async {
    for (final c in courses) {
      await subscribeToCourse(c);
    }
  }

  /// Unsubscribe from all provided courses.
  Future<void> unsubscribeFromAllCourses(List<String> courses) async {
    for (final c in courses) {
      await unsubscribeFromCourse(c);
    }
  }

  // ─── Private helpers ──────────────────────────────────────────────────────

  String _topicName(String courseName) {
    return 'course_${courseName.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '_')}';
  }

  /// Called when a notification is tapped while app is in foreground/background.
  void _handleNotificationTap(RemoteMessage message) {
    _navigateToAnnouncements();
  }

  /// Called when a local notification (shown in foreground) is tapped.
  void _onLocalNotificationTap(NotificationResponse response) {
    _navigateToAnnouncements();
  }

  /// Deep-link to the announcements tab.
  void _navigateToAnnouncements() {
    final context = navigatorKey?.currentContext;
    if (context != null) {
      GoRouter.of(context).go('/student/announcements');
    }
  }

  void _handleForegroundMessage(RemoteMessage message) {
    final notification = message.notification;
    if (notification == null) return;

    _localNotifications.show(
      notification.hashCode,
      notification.title,
      notification.body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          _channel.id,
          _channel.name,
          channelDescription: _channel.description,
          icon: '@mipmap/ic_launcher',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: const DarwinNotificationDetails(),
      ),
    );
  }
}
