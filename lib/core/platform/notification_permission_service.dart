import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Abstraction over the platform-specific notification permission flow.
///
/// Mirrors the shape of `ScreenTimePermissionService`. Tests inject a fake
/// via `notificationPermissionServiceProvider.overrideWithValue(...)`.
///
/// iOS: backed by `UNUserNotificationCenter.requestAuthorization` through a
/// `MethodChannel` defined in `ios/Runner/AppDelegate.swift`. Reference:
/// https://developer.apple.com/documentation/usernotifications/asking-permission-to-use-notifications
///
/// Android: Phase 8 lands the real `POST_NOTIFICATIONS` runtime permission
/// flow via `MethodChannel`. Until then the Android impl returns `false`
/// (no permission). Reference:
/// https://developer.android.com/develop/ui/views/notifications/notification-permission
abstract class NotificationPermissionService {
  Future<bool> requestPermission();
}

class StubNotificationPermissionService
    implements NotificationPermissionService {
  const StubNotificationPermissionService();

  @override
  Future<bool> requestPermission() async => false;
}

class IosNotificationPermissionService
    implements NotificationPermissionService {
  const IosNotificationPermissionService();

  static const _channel = MethodChannel('com.brainrot/notifications');

  @override
  Future<bool> requestPermission() async {
    try {
      final granted = await _channel.invokeMethod<bool>('requestPermission');
      return granted ?? false;
    } on PlatformException catch (e, st) {
      developer.log(
        'iOS notification permission request failed',
        name: 'NotificationPermissionService',
        error: e,
        stackTrace: st,
      );
      return false;
    }
  }
}

class AndroidNotificationPermissionService
    implements NotificationPermissionService {
  const AndroidNotificationPermissionService();

  // TODO(phase-8): wire to POST_NOTIFICATIONS runtime permission via
  // MethodChannel('com.brainrot/notifications') when the Android side lands.
  @override
  Future<bool> requestPermission() async => false;
}

final notificationPermissionServiceProvider =
    Provider<NotificationPermissionService>((ref) {
  if (defaultTargetPlatform == TargetPlatform.iOS) {
    return const IosNotificationPermissionService();
  }
  if (defaultTargetPlatform == TargetPlatform.android) {
    return const AndroidNotificationPermissionService();
  }
  return const StubNotificationPermissionService();
});
