import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:brainrot/data/db/database.dart';
import 'package:brainrot/features/goals/goals_page.dart';
import 'package:brainrot/shared/providers/providers.dart';

void main() {
  testWidgets('Goals shows empty state when no limits', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: const MaterialApp(home: GoalsPage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('No limits yet'), findsOneWidget);
    expect(find.text('Add a limit'), findsOneWidget);
  });
}
