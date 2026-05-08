import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Abstraction over the platform-specific screen-time permission flow.
///
/// - **Android (Phase 8, real impl):** wraps the native `PACKAGE_USAGE_STATS`
///   special permission via `AppOpsManager` + `Settings.ACTION_USAGE_ACCESS_SETTINGS`.
///   `requestAuthorization()` here means "send the user to Settings and re-check
///   on resume" — there is no in-app system sheet for this special permission.
/// - **iOS (Phase 11, pending):** will wrap `AuthorizationCenter.requestAuthorization(.individual)`
///   from the `FamilyControls` framework. Until then iOS falls back to the
///   Stub which always reports declined.
abstract class ScreenTimePermissionService {
  Future<bool> hasPermission();
  Future<bool> requestAuthorization();
  Future<void> openSystemSettings();
}

class StubScreenTimePermissionService implements ScreenTimePermissionService {
  const StubScreenTimePermissionService();

  @override
  Future<bool> hasPermission() async => false;

  @override
  Future<bool> requestAuthorization() async => false;

  @override
  Future<void> openSystemSettings() async {}
}

class AndroidScreenTimePermissionService
    implements ScreenTimePermissionService {
  const AndroidScreenTimePermissionService();

  static const _channel = MethodChannel('brainrot/usage_stats');

  @override
  Future<bool> hasPermission() async {
    try {
      final granted = await _channel.invokeMethod<bool>('hasPermission');
      return granted ?? false;
    } on PlatformException catch (e, st) {
      developer.log(
        'Android usage-stats hasPermission failed',
        name: 'ScreenTimePermissionService',
        error: e,
        stackTrace: st,
      );
      return false;
    } on MissingPluginException {
      // Tests / iOS / non-Android contexts where the channel handler isn't
      // registered. Treat as "not granted" so the UI can fall back to mock
      // or empty state without surfacing an error.
      return false;
    }
  }

  /// Android special permissions are not granted via runtime dialog. The only
  /// path is sending the user to the system Usage Access settings page; the
  /// caller should re-poll [hasPermission] when the app resumes.
  @override
  Future<bool> requestAuthorization() async {
    await openSystemSettings();
    return hasPermission();
  }

  @override
  Future<void> openSystemSettings() async {
    try {
      await _channel.invokeMethod<void>('openSettings');
    } on PlatformException catch (e, st) {
      developer.log(
        'Android usage-stats openSettings failed',
        name: 'ScreenTimePermissionService',
        error: e,
        stackTrace: st,
      );
    } on MissingPluginException {
      // No native handler registered (tests / non-Android). No-op.
    }
  }
}

final screenTimePermissionServiceProvider =
    Provider<ScreenTimePermissionService>((ref) {
  if (defaultTargetPlatform == TargetPlatform.android) {
    return const AndroidScreenTimePermissionService();
  }
  // iOS gets the real impl in Phase 11.
  return const StubScreenTimePermissionService();
});
