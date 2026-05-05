import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/providers/providers.dart';

/// Marks onboarding finished so the splash routes to /home next launch.
Future<void> markOnboardingComplete(WidgetRef ref) async {
  await ref.read(settingsRepositoryProvider).setOnboardingComplete(true);
}
