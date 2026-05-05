import 'brainrot_level.dart';

class BrainrotCalculator {
  const BrainrotCalculator({
    required this.healthyAtMinutes,
    required this.neutralAtMinutes,
    required this.rottingAtMinutes,
    required this.cookedAtMinutes,
  });

  static const defaultScale = BrainrotCalculator(
    healthyAtMinutes: 60,
    neutralAtMinutes: 180,
    rottingAtMinutes: 300,
    cookedAtMinutes: 480,
  );

  final int healthyAtMinutes;
  final int neutralAtMinutes;
  final int rottingAtMinutes;
  final int cookedAtMinutes;

  BrainrotLevel levelFor(Duration screenTime, {Duration? studyOffset}) {
    final adjusted = studyOffset == null
        ? screenTime
        : Duration(
            minutes: (screenTime.inMinutes - studyOffset.inMinutes)
                .clamp(0, 1 << 30),
          );
    final m = adjusted.inMinutes;
    if (m < healthyAtMinutes) return BrainrotLevel.sharp;
    if (m < neutralAtMinutes) return BrainrotLevel.healthy;
    if (m < rottingAtMinutes) return BrainrotLevel.neutral;
    if (m < cookedAtMinutes) return BrainrotLevel.rotting;
    return BrainrotLevel.cooked;
  }
}
