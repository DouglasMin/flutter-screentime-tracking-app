import 'package:flutter_test/flutter_test.dart';
import 'package:brainrot/domain/brainrot_level.dart';

void main() {
  group('BrainrotLevel', () {
    test('has 5 levels in order sharp..cooked', () {
      expect(BrainrotLevel.values, [
        BrainrotLevel.sharp,
        BrainrotLevel.healthy,
        BrainrotLevel.neutral,
        BrainrotLevel.rotting,
        BrainrotLevel.cooked,
      ]);
    });

    test('has displayName for each level', () {
      expect(BrainrotLevel.sharp.displayName, 'Sharp');
      expect(BrainrotLevel.cooked.displayName, 'Cooked');
    });

    test('has placeholder emoji for each level', () {
      expect(BrainrotLevel.sharp.emoji, '🤩');
      expect(BrainrotLevel.cooked.emoji, '🤯');
    });
  });
}
