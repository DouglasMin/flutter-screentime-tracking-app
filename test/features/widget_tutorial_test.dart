import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:brainrot/data/db/database.dart';
import 'package:brainrot/features/onboarding/widget_tutorial_page.dart';
import 'package:brainrot/shared/providers/providers.dart';

void main() {
  testWidgets('WidgetTutorialPage shows tutorial and action buttons', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: const MaterialApp(home: WidgetTutorialPage()),
      ),
    );

    expect(find.text('📱'), findsOneWidget);
    expect(find.text('Add the widget'), findsOneWidget);
    expect(find.text('See your brainrot level at a glance on your home screen and lock screen.'), findsOneWidget);
    expect(find.text('How to add:'), findsOneWidget);
    expect(find.text('1. Long-press on your home screen'), findsOneWidget);
    expect(find.text('2. Tap the + button'), findsOneWidget);
    expect(find.text('3. Search for "Brainrot"'), findsOneWidget);
    expect(find.text('4. Choose your preferred size'), findsOneWidget);
    expect(find.text('Show me'), findsOneWidget);
    expect(find.text('I\'ll do it later'), findsOneWidget);
  });
}
