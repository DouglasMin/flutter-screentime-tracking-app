import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:brainrot/app.dart';
import 'package:brainrot/data/db/database.dart';
import 'package:brainrot/data/repositories/settings_repository.dart';
import 'package:brainrot/features/home/mock_today_provider.dart';
import 'package:brainrot/features/home/today_provider.dart';
import 'package:brainrot/shared/providers/providers.dart';

void main() {
  testWidgets('starts on Home tab and can switch tabs', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    // Skip onboarding so splash routes to /home.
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
    // Wait past splash min-delay + flag read.
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();

    expect(find.text('Home'), findsWidgets);

    await tester.tap(find.byIcon(Icons.bar_chart_outlined));
    await tester.pumpAndSettle();
    expect(find.text('History'), findsWidgets);

    await tester.tap(find.byIcon(Icons.flag_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Goals'), findsWidgets);

    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsWidgets);
  });
}
