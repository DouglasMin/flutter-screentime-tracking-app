import 'package:flutter_test/flutter_test.dart';
import 'package:brainrot/domain/brainrot_calculator.dart';
import 'package:brainrot/domain/brainrot_level.dart';

void main() {
  group('BrainrotCalculator with default thresholds (1/3/5/8 hours)', () {
    test('< 1h → sharp', () {
      expect(
        BrainrotCalculator.defaultScale.levelFor(const Duration(minutes: 30)),
        BrainrotLevel.sharp,
      );
      expect(
        BrainrotCalculator.defaultScale.levelFor(const Duration(minutes: 59)),
        BrainrotLevel.sharp,
      );
    });
    test('1h..3h → healthy', () {
      expect(
        BrainrotCalculator.defaultScale.levelFor(const Duration(hours: 1)),
        BrainrotLevel.healthy,
      );
      expect(
        BrainrotCalculator.defaultScale
            .levelFor(const Duration(hours: 2, minutes: 59)),
        BrainrotLevel.healthy,
      );
    });
    test('3h..5h → neutral', () {
      expect(
        BrainrotCalculator.defaultScale.levelFor(const Duration(hours: 3)),
        BrainrotLevel.neutral,
      );
      expect(
        BrainrotCalculator.defaultScale
            .levelFor(const Duration(hours: 4, minutes: 59)),
        BrainrotLevel.neutral,
      );
    });
    test('5h..8h → rotting', () {
      expect(
        BrainrotCalculator.defaultScale.levelFor(const Duration(hours: 5)),
        BrainrotLevel.rotting,
      );
      expect(
        BrainrotCalculator.defaultScale
            .levelFor(const Duration(hours: 7, minutes: 59)),
        BrainrotLevel.rotting,
      );
    });
    test('>= 8h → cooked', () {
      expect(
        BrainrotCalculator.defaultScale.levelFor(const Duration(hours: 8)),
        BrainrotLevel.cooked,
      );
      expect(
        BrainrotCalculator.defaultScale.levelFor(const Duration(hours: 14)),
        BrainrotLevel.cooked,
      );
    });
  });

  group('study offset', () {
    test('subtracts study time before mapping when enabled', () {
      const scale = BrainrotCalculator.defaultScale;
      // 6h screen - 4h study = 2h → healthy
      expect(
        scale.levelFor(
          const Duration(hours: 6),
          studyOffset: const Duration(hours: 4),
        ),
        BrainrotLevel.healthy,
      );
    });
    test('does not produce negative time', () {
      const scale = BrainrotCalculator.defaultScale;
      expect(
        scale.levelFor(
          const Duration(hours: 1),
          studyOffset: const Duration(hours: 5),
        ),
        BrainrotLevel.sharp,
      );
    });
  });
}
