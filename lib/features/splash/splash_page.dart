import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../shared/providers/providers.dart';

/// First screen shown after the system Launch Screen.
///
/// TODO(logo): replace the placeholder 🧠 emoji with the brand logo once the
/// asset lands at `assets/logo/logo_master.png` (1024×1024, content within
/// center 800×800, transparent background). Wire it via:
///   `Image.asset('assets/logo/logo_master.png', width: 160)`
/// and add the asset path to `pubspec.yaml` under `flutter > assets`.
class SplashPage extends ConsumerStatefulWidget {
  const SplashPage({super.key});

  @override
  ConsumerState<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends ConsumerState<SplashPage> {
  @override
  void initState() {
    super.initState();
    _decideRoute();
  }

  Future<void> _decideRoute() async {
    // Minimum visible time so the splash isn't a flash on fast devices.
    final minDelay = Future<void>.delayed(const Duration(milliseconds: 500));
    final settings = ref.read(settingsRepositoryProvider);
    final onboardingDone = await settings.getOnboardingComplete();
    await minDelay;
    if (!mounted) return;
    context.go(onboardingDone ? '/home' : '/onboarding/intro');
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        // TODO(logo): swap for Image.asset('assets/logo/logo_master.png').
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('🧠', style: TextStyle(fontSize: 120)),
            SizedBox(height: 16),
            Text(
              'Brainrot',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
