import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:focusflow/core/utils/logger.dart';

/// Lightweight wrapper around `flutter_local_notifications` for end-of-
/// session reminders. Surfaces a friendly API and silently no-ops on
/// platforms / configurations where the plugin would fail to schedule.
class NotificationsController {
  NotificationsController({FlutterLocalNotificationsPlugin? plugin})
      : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  static const int _phaseEndId = 1001;
  static const AndroidNotificationDetails _androidDetails =
      AndroidNotificationDetails(
    'focusflow_phase',
    'Focus session reminders',
    channelDescription: 'Notified when a focus or break interval ends.',
    importance: Importance.high,
    priority: Priority.high,
  );

  Future<void> init() async {
    if (_initialized) return;
    try {
      await _plugin.initialize(
        const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        ),
      );
      _initialized = true;
    } on Object catch (e, st) {
      AppLogger.error('Notifications', 'init failed', st, e);
    }
  }

  /// Show an immediate notification when a focus / break phase ends.
  Future<void> notifyPhaseEnd({required String title, required String body}) async {
    if (!_initialized) return;
    try {
      await _plugin.show(
        _phaseEndId,
        title,
        body,
        const NotificationDetails(android: _androidDetails),
      );
    } on Object catch (e, st) {
      if (kDebugMode) {
        AppLogger.error('Notifications', 'show failed', st, e);
      }
    }
  }

  Future<void> cancelAll() => _plugin.cancelAll();
}

final Provider<NotificationsController> notificationsControllerProvider =
    Provider<NotificationsController>((Ref _) => NotificationsController());
