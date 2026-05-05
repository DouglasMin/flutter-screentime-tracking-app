import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:brainrot/app.dart';
import 'package:brainrot/data/db/database.dart';
import 'package:brainrot/shared/providers/providers.dart';
import 'package:brainrot/core/platform/screen_time_permission_service.dart';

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

void main() {
  testWidgets(
    'stub permission service routes to granted branch (stub returns true for testing)',
    (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [databaseProvider.overrideWithValue(db)],
          child: const BrainrotApp(),
        ),
      );
      // splash → intro
      await tester.pump(const Duration(milliseconds: 700));
      await tester.pumpAndSettle();
      // skip intro to permission
      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();
      // tap Continue → stub returns true → granted
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(find.text('You\'re in!'), findsOneWidget);
    },
  );

  testWidgets(
    'overriding service to decline routes to declined branch',
    (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            screenTimePermissionServiceProvider
                .overrideWithValue(_FakeDeclineSvc()),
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
    },
  );

  testWidgets(
    'overriding service to grant=true routes to granted branch',
    (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            screenTimePermissionServiceProvider
                .overrideWithValue(_FakeGrantSvc()),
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
      expect(find.text('You\'re in!'), findsOneWidget);
    },
  );
}
