import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:brainrot/data/db/database.dart';
import 'package:brainrot/features/onboarding/permission_declined_page.dart';
import 'package:brainrot/shared/providers/providers.dart';

void main() {
  testWidgets('PermissionDeclinedPage shows limited functionality message', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: const MaterialApp(home: PermissionDeclinedPage()),
      ),
    );

    expect(find.text('😕'), findsOneWidget);
    expect(find.text('Limited functionality'), findsOneWidget);
    expect(find.text('Without Screen Time access, we can\'t track your usage. '
        'You can still explore the app, but most features won\'t work.'), findsOneWidget);
    expect(find.text('What won\'t work:'), findsOneWidget);
    expect(find.text('• Daily screen time tracking'), findsOneWidget);
    expect(find.text('• Per-app usage breakdown'), findsOneWidget);
    expect(find.text('• Limit alerts and notifications'), findsOneWidget);
    expect(find.text('• Widgets (home and lock screen)'), findsOneWidget);
    expect(find.text('Open Settings'), findsOneWidget);
    expect(find.text('Continue without tracking'), findsOneWidget);
  });
}
