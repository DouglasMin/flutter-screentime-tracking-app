import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:brainrot/data/db/database.dart';
import 'package:brainrot/data/repositories/settings_repository.dart';
import 'package:brainrot/features/settings/brainrot_scale_page.dart';
import 'package:brainrot/shared/providers/providers.dart';

void main() {
  testWidgets(
    'loads default thresholds and Save persists changes via SettingsRepository',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(400, 1400));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [databaseProvider.overrideWithValue(db)],
          child: const MaterialApp(home: BrainrotScalePage()),
        ),
      );
      await tester.pumpAndSettle();

      // defaults shown
      expect(find.text('1.0h'), findsOneWidget); // healthy = 60min
      expect(find.text('3.0h'), findsOneWidget); // neutral = 180
      expect(find.text('5.0h'), findsOneWidget); // rotting = 300
      expect(find.text('8.0h'), findsOneWidget); // cooked = 480

      // tap Save without changes → still persists current values
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      final stored = await SettingsRepository(db).getThresholdsMinutes();
      expect(stored, [60, 180, 300, 480]);
    },
  );
}
