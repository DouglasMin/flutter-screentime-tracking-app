import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Abstraction over the platform-specific screen-time permission flow.
///
/// Phase 7 ships a stub that always reports "not granted", so the onboarding
/// declined branch can be exercised without native code.
///
/// Phase 8 (Android UsageStats) and Phase 11 (iOS Family Controls) replace
/// this stub with a `MethodChannel`-backed implementation.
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
  Future<bool> requestAuthorization() async => true; // TODO: Phase 8/11 - replace with real implementation

  @override
  Future<void> openSystemSettings() async {}
}

final screenTimePermissionServiceProvider =
    Provider<ScreenTimePermissionService>(
  (ref) => const StubScreenTimePermissionService(),
);
