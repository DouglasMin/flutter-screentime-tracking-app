import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:brainrot/app.dart';
import 'package:brainrot/core/platform/notification_permission_service.dart';
import 'package:brainrot/core/platform/screen_time_permission_service.dart';
import 'package:brainrot/data/db/database.dart';
import 'package:brainrot/shared/providers/providers.dart';

class _FakeGrantSvc implements ScreenTimePermissionService {
  @override
  Future<bool> hasPermission() async => false;
  @override
  Future<bool> requestAuthorization() async => true;
  @override
  Future<void> openSystemSettings() async {}
}

class _FakeDeclineSvc implements ScreenTimePermissionService {
  @override
  Future<bool> hasPermission() async => false;
  @override
  Future<bool> requestAuthorization() async => false;
  @override
  Future<void> openSystemSettings() async {}
}

class _RecordingNotifSvc implements NotificationPermissionService {
  bool wasCalled = false;
  @override
  Future<bool> requestPermission() async {
    wasCalled = true;
    return true;
  }
}

void main() {
  testWidgets(
    'Continue → widget tutorial when Screen Time granted '
    '(notification permission also requested)',
    (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final notif = _RecordingNotifSvc();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            screenTimePermissionServiceProvider
                .overrideWithValue(_FakeGrantSvc()),
            notificationPermissionServiceProvider.overrideWithValue(notif),
          ],
          child: const BrainrotApp(),
        ),
      );
      await tester.pump(const Duration(milliseconds: 700));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      // Lands directly on widget tutorial — granted page no longer exists.
      expect(find.text('Add the widget'), findsOneWidget);
      // Notification permission was requested as part of the same flow.
      expect(notif.wasCalled, isTrue);
    },
  );

  testWidgets(
    'Continue → declined page when Screen Time denied '
    '(notification permission NOT requested)',
    (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final notif = _RecordingNotifSvc();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            screenTimePermissionServiceProvider
                .overrideWithValue(_FakeDeclineSvc()),
            notificationPermissionServiceProvider.overrideWithValue(notif),
          ],
          child: const BrainrotApp(),
        ),
      );
      await tester.pump(const Duration(milliseconds: 700));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      expect(find.text('Limited functionality'), findsOneWidget);
      // No notification ask happens when Screen Time is denied.
      expect(notif.wasCalled, isFalse);
    },
  );
}
