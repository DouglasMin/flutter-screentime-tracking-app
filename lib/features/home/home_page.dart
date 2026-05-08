import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format/duration_format.dart';
import '../../domain/models/brainrot_state.dart';
import 'mock_today_provider.dart';
import 'today_provider.dart';
import 'widgets/character_hero.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncToday = ref.watch(liveTodayProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Today'),
        actions: [
          IconButton(icon: const Icon(Icons.add), onPressed: () {}),
        ],
      ),
      body: asyncToday.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (today) => _HomeBody(today: today),
      ),
    );
  }
}

class _HomeBody extends ConsumerWidget {
  const _HomeBody({required this.today});

  final BrainrotState today;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final yest = ref.watch(yesterdayMockProvider);
    final delta = today.totalScreenTime - yest.totalScreenTime;
    final deltaUp = !delta.isNegative && delta != Duration.zero;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        CharacterHero(level: today.level),
        const SizedBox(height: 16),
        Text(
          formatHm(today.totalScreenTime),
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w800),
        ),
        const Text(
          'screen time today',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.grey),
        ),
        const SizedBox(height: 4),
        Text(
          '${deltaUp ? "▲" : "▼"} ${formatHm(delta.abs())} vs yesterday',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: deltaUp ? Colors.red.shade700 : Colors.green.shade700,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 24),
        const Text(
          'TOP APPS',
          style: TextStyle(
            fontSize: 11,
            color: Colors.grey,
            letterSpacing: 0.5,
            fontWeight: FontWeight.w700,
          ),
        ),
        const Divider(),
        ...today.topApps.map(
          (a) => ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.apps),
            title: Text(a.displayName),
            trailing: Text(
              formatHm(a.duration),
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ],
    );
  }
}
