import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/platform/screen_time_permission_service.dart';
import '../../shared/providers/providers.dart';

class PermissionDeclinedPage extends ConsumerWidget {
  const PermissionDeclinedPage({super.key});

  Future<void> _openSettings(WidgetRef ref) async {
    final svc = ref.read(screenTimePermissionServiceProvider);
    await svc.openSystemSettings();
  }

  Future<void> _continueWithoutTracking(BuildContext context, WidgetRef ref) async {
    final repo = ref.read(settingsRepositoryProvider);
    await repo.setOnboardingComplete(true);
    if (!context.mounted) return;
    context.go('/home');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () => context.go('/onboarding/permission'),
                ),
              ),
              const Spacer(),
              const Text('😕', style: TextStyle(fontSize: 72)),
              const SizedBox(height: 16),
              const Text(
                'Limited functionality',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Without Screen Time access, we can\'t track your usage. '
                'You can still explore the app, but most features won\'t work.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'What won\'t work:',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    SizedBox(height: 6),
                    Text('• Daily screen time tracking'),
                    Text('• Per-app usage breakdown'),
                    Text('• Limit alerts and notifications'),
                    Text('• Widgets (home and lock screen)'),
                  ],
                ),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => _openSettings(ref),
                  child: const Text('Open Settings'),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: () => _continueWithoutTracking(context, ref),
                  child: const Text('Continue without tracking'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
