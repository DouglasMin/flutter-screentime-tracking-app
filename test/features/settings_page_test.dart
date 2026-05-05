import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:brainrot/data/db/database.dart';
import 'package:brainrot/features/settings/settings_page.dart';
import 'package:brainrot/shared/providers/providers.dart';

void main() {
  testWidgets('Settings shows all 7 section headers', (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 3000));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: const MaterialApp(home: SettingsPage()),
      ),
    );
    await tester.pumpAndSettle();

    for (final header in [
      'PERMISSIONS',
      'BRAINROT SCALE',
      'WIDGETS',
      'NOTIFICATIONS',
      'APPEARANCE',
      'DATA & PRIVACY',
      'ABOUT',
    ]) {
      expect(find.text(header), findsOneWidget, reason: 'missing: $header');
    }

    // Spec §10: no "App blocking" row in v1.
    expect(find.text('App blocking'), findsNothing);
  });

  testWidgets(
    'Brainrot scale row shows defaults 1/3/5/8 h before user changes them',
    (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [databaseProvider.overrideWithValue(db)],
          child: const MaterialApp(home: SettingsPage()),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('1 / 3 / 5 / 8 h'), findsOneWidget);
    },
  );
}
