import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:brainrot/app.dart';
import 'package:brainrot/core/platform/notification_permission_service.dart';
import 'package:brainrot/data/db/database.dart';
import 'package:brainrot/shared/providers/providers.dart';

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
    'Continue requests notification permission and routes to widget tutorial',
    (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final notif = _RecordingNotifSvc();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            notificationPermissionServiceProvider.overrideWithValue(notif),
          ],
          child: const BrainrotApp(),
        ),
      );
      await tester.pump(const Duration(milliseconds: 700));
      await tester.pumpAndSettle();
      // intro slide 1 → Skip → notification page
      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();
      expect(find.text('Stay on track with alerts'), findsOneWidget);

      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      expect(notif.wasCalled, isTrue);
      // Lands on widget tutorial.
      expect(find.text('Add the widget'), findsOneWidget);
    },
  );

  testWidgets(
    'Maybe later skips notification request and routes to widget tutorial',
    (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final notif = _RecordingNotifSvc();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            notificationPermissionServiceProvider.overrideWithValue(notif),
          ],
          child: const BrainrotApp(),
        ),
      );
      await tester.pump(const Duration(milliseconds: 700));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Maybe later'));
      await tester.pumpAndSettle();

      expect(notif.wasCalled, isFalse);
      expect(find.text('Add the widget'), findsOneWidget);
    },
  );
}
