import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/platform/screen_time_permission_service.dart';

class PermissionExplainerPage extends ConsumerStatefulWidget {
  const PermissionExplainerPage({super.key});

  @override
  ConsumerState<PermissionExplainerPage> createState() =>
      _PermissionExplainerPageState();
}

class _PermissionExplainerPageState
    extends ConsumerState<PermissionExplainerPage> {
  bool _requesting = false;

  Future<void> _continue() async {
    setState(() => _requesting = true);
    final svc = ref.read(screenTimePermissionServiceProvider);
    final granted = await svc.requestAuthorization();
    if (!mounted) return;
    context.go(
      granted ? '/onboarding/granted' : '/onboarding/declined',
    );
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
              const Text('⏰', style: TextStyle(fontSize: 72)),
              const SizedBox(height: 16),
              const Text(
                'Allow Screen Time access',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'iOS will ask you to approve. We need this to read your '
                'daily app usage. We don\'t see what you do — only how long.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),
              const SizedBox(height: 24),
              const _Bullets(),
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
            ],
          ),
        ),
      ),
    );
  }
}

class _Bullets extends StatelessWidget {
  const _Bullets();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'What we use:',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          SizedBox(height: 6),
          Text('• Total screen time per day'),
          Text('• Categories (social, games, study)'),
          Text('• Threshold alerts you set'),
        ],
      ),
    );
  }
}
