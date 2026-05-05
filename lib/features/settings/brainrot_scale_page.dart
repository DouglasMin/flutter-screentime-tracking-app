import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/brainrot_level.dart';
import 'providers.dart';

class BrainrotScalePage extends ConsumerStatefulWidget {
  const BrainrotScalePage({super.key});

  @override
  ConsumerState<BrainrotScalePage> createState() =>
      _BrainrotScalePageState();
}

class _BrainrotScalePageState extends ConsumerState<BrainrotScalePage> {
  List<int>? _draft;
  bool _saving = false;

  @override
  Widget build(BuildContext context) {
    final asyncThresholds = ref.watch(thresholdsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Brainrot scale')),
      body: asyncThresholds.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (thresholds) {
          _draft ??= List.of(thresholds);
          return _Editor(
            draft: _draft!,
            onChanged: (next) => setState(() => _draft = next),
            saving: _saving,
            onSave: _save,
            onReset: () => setState(() => _draft = const [60, 180, 300, 480]),
          );
        },
      ),
    );
  }

  Future<void> _save() async {
    final v = _draft;
    if (v == null) return;
    setState(() => _saving = true);
    await ref.read(setThresholdsProvider)(v);
    if (mounted) {
      setState(() => _saving = false);
      Navigator.of(context).maybePop();
    }
  }
}

class _Editor extends StatelessWidget {
  const _Editor({
    required this.draft,
    required this.onChanged,
    required this.saving,
    required this.onSave,
    required this.onReset,
  });

  final List<int> draft;
  final ValueChanged<List<int>> onChanged;
  final bool saving;
  final VoidCallback onSave;
  final VoidCallback onReset;

  static const _labels = ['Healthy from', 'Neutral from', 'Rotting from', 'Cooked from'];
  static const _emojis = ['😊', '😐', '😩', '🤯'];

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'Tune the screen-time thresholds for each brainrot level.\n\n'
          'Below "Healthy from" is Sharp 🤩. The four sliders set when the next level kicks in.',
          style: TextStyle(color: Colors.grey),
        ),
        const SizedBox(height: 24),
        for (var i = 0; i < 4; i++) _buildSlider(i),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: saving ? null : onReset,
                child: const Text('Reset to defaults'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton(
                onPressed: saving ? null : onSave,
                child: saving
                    ? const SizedBox(
                        height: 16,
                        width: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Save'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        const _Preview(),
      ],
    );
  }

  Widget _buildSlider(int index) {
    final minutes = draft[index];
    final hours = minutes / 60.0;
    final lowerBound = index == 0 ? 15 : draft[index - 1] + 15;
    final upperBound = index == 3 ? 1440 : draft[index + 1] - 15;

    final clampedMin = lowerBound;
    final clampedMax = upperBound < clampedMin + 15 ? clampedMin + 15 : upperBound;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(_emojis[index], style: const TextStyle(fontSize: 24)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _labels[index],
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              Text(
                '${hours.toStringAsFixed(1)}h',
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          Slider(
            value: minutes.toDouble().clamp(
                  clampedMin.toDouble(),
                  clampedMax.toDouble(),
                ),
            min: clampedMin.toDouble(),
            max: clampedMax.toDouble(),
            divisions: ((clampedMax - clampedMin) ~/ 15).clamp(1, 1000),
            label: '${minutes}m',
            onChanged: (v) {
              final next = List<int>.of(draft);
              next[index] = v.round();
              onChanged(next);
            },
          ),
        ],
      ),
    );
  }
}

class _Preview extends StatelessWidget {
  const _Preview();

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        for (final lvl in BrainrotLevel.values)
          Column(
            children: [
              Text(lvl.emoji, style: const TextStyle(fontSize: 32)),
              const SizedBox(height: 2),
              Text(
                lvl.displayName,
                style: const TextStyle(fontSize: 11, color: Colors.grey),
              ),
            ],
          ),
      ],
    );
  }
}
