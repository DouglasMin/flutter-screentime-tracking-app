import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/platform/notification_permission_service.dart';

/// Phase 7 onboarding — single permission step that asks for notifications.
///
/// Screen Time / Family Controls authorization is intentionally out of Phase 7;
/// it requires the Apple Family Controls entitlement and a separate native
/// implementation that lands in Phase 11. When that arrives, a Screen Time
/// pre-prompt page is inserted before this page in the onboarding route.
class NotificationPermissionPage extends ConsumerStatefulWidget {
  const NotificationPermissionPage({super.key});

  @override
  ConsumerState<NotificationPermissionPage> createState() =>
      _NotificationPermissionPageState();
}

class _NotificationPermissionPageState
    extends ConsumerState<NotificationPermissionPage> {
  bool _requesting = false;

  Future<void> _continue() async {
    setState(() => _requesting = true);
    final notif = ref.read(notificationPermissionServiceProvider);
    await notif.requestPermission();
    if (!mounted) return;
    context.go('/onboarding/widget-tutorial');
  }

  @override
  Widget build(BuildContext context) {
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
                  onPressed: () => context.go('/onboarding/intro'),
                ),
              ),
              const Spacer(),
              const Text('🔔', style: TextStyle(fontSize: 72)),
              const SizedBox(height: 16),
              const Text(
                'Stay on track with alerts',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 12),
              const Text(
                'Allow notifications so we can let you know when you\'re '
                'about to cross a limit you set.',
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
                      'You\'ll get a notification when:',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    SizedBox(height: 6),
                    Text('• You hit 50% / 80% / 100% of a daily limit'),
                    Text('• You set a daily summary time'),
                    Text('• Quiet hours are honored automatically'),
                  ],
                ),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _requesting ? null : _continue,
                  child: _requesting
                      ? const SizedBox(
                          height: 16,
                          width: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Continue'),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: _requesting
                      ? null
                      : () => context.go('/onboarding/widget-tutorial'),
                  child: const Text('Maybe later'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
