import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:brainrot/features/home/home_page.dart';
import 'package:brainrot/features/home/mock_today_provider.dart';
import 'package:brainrot/features/home/today_provider.dart';

void main() {
  testWidgets(
    'Home shows level emoji, screen time, and top app names (mock fallback)',
    (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          // Bypass platform / DB / sync — just feed Home the canonical mock.
          overrides: [
            liveTodayProvider.overrideWith(
              (ref) async => ref.watch(todayMockProvider),
            ),
          ],
          child: const MaterialApp(home: HomePage()),
        ),
      );
      await tester.pump(); // initial frame (Loading)
      await tester.pump(const Duration(milliseconds: 50)); // resolve future

      expect(find.text('😩'), findsOneWidget); // Rotting (5h23m)
      expect(find.text('5h 23m'), findsOneWidget);
      expect(find.text('TikTok'), findsOneWidget);
      expect(find.text('Instagram'), findsOneWidget);
      expect(find.text('YouTube'), findsOneWidget);
    },
  );
}
