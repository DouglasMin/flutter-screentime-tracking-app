import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:brainrot/app.dart';
import 'package:brainrot/data/db/database.dart';
import 'package:brainrot/data/repositories/settings_repository.dart';
import 'package:brainrot/features/home/mock_today_provider.dart';
import 'package:brainrot/features/home/today_provider.dart';
import 'package:brainrot/shared/providers/providers.dart';

void main() {
  testWidgets('first launch routes splash → onboarding intro', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          liveTodayProvider.overrideWith(
            (ref) async => ref.watch(todayMockProvider),
          ),
        ],
        child: const BrainrotApp(),
      ),
    );
    // splash visible while loading flag
    expect(find.text('Brainrot'), findsOneWidget);
    // wait past minimum splash delay + flag read
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();
    // Should show intro page with Skip button
    expect(find.text('Skip'), findsOneWidget);
  });

  testWidgets(
    'subsequent launch routes splash → home (onboarding flag set)',
    (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      await SettingsRepository(db).setOnboardingComplete(true);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
          databaseProvider.overrideWithValue(db),
          liveTodayProvider.overrideWith(
            (ref) async => ref.watch(todayMockProvider),
          ),
        ],
          child: const BrainrotApp(),
        ),
      );
      await tester.pump(const Duration(milliseconds: 700));
      await tester.pumpAndSettle();
      // Bottom-nav shell shows up (Home tab title)
      expect(find.text('Today'), findsOneWidget);
    },
  );
}
