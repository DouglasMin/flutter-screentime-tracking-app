import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:brainrot/data/db/database.dart';
import 'package:brainrot/data/repositories/limit_repository.dart';
import 'package:brainrot/features/goals/add_limit_sheet.dart';
import 'package:brainrot/shared/providers/providers.dart';

void main() {
  testWidgets('Save inserts a Limit row', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: const MaterialApp(home: Scaffold(body: AddLimitSheet())),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    final all = await LimitRepository(db).listAll();
    expect(all.length, 1);
    expect(all.first.targetId, 'com.tiktok');
    expect(all.first.dailyMax.inMinutes, 90);
    expect(all.first.notifyAtPercent, [80, 100]);
  });
}
