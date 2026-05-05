import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:brainrot/data/db/database.dart';
import 'package:brainrot/features/onboarding/permission_granted_page.dart';
import 'package:brainrot/shared/providers/providers.dart';

void main() {
  testWidgets('PermissionGrantedPage shows success message and continue button', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: const MaterialApp(home: PermissionGrantedPage()),
      ),
    );

    expect(find.text('🎉'), findsOneWidget);
    expect(find.text('You\'re in!'), findsOneWidget);
    expect(find.text('We can now track your screen time and help you stay mindful.'), findsOneWidget);
    expect(find.text('One more thing:'), findsOneWidget);
    expect(find.text('Enable notifications to get alerts when you hit your limits.'), findsOneWidget);
    expect(find.text('Continue'), findsOneWidget);
  });
}
