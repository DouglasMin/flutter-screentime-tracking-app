import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format/duration_format.dart';
import '../../domain/models/limit.dart';
import 'providers.dart';

class AddLimitSheet extends ConsumerStatefulWidget {
  const AddLimitSheet({super.key});

  @override
  ConsumerState<AddLimitSheet> createState() => _AddLimitSheetState();
}

class _AddLimitSheetState extends ConsumerState<AddLimitSheet> {
  LimitType _type = LimitType.app;
  final _targetController = TextEditingController(text: 'com.tiktok');
  double _minutes = 90;
  final _notify = <int>{80, 100};
  bool _saving = false;

  @override
  void dispose() {
    _targetController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
        left: 16,
        right: 16,
        top: 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Center(
            child: Text(
              'New limit',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(height: 16),

          const Text(
            'TYPE',
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey,
              letterSpacing: 0.4,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          SegmentedButton<LimitType>(
            segments: const [
              ButtonSegment(value: LimitType.app, label: Text('App')),
              ButtonSegment(
                value: LimitType.category,
                label: Text('Category'),
              ),
              ButtonSegment(value: LimitType.total, label: Text('Total')),
            ],
            selected: {_type},
            onSelectionChanged: (s) => setState(() => _type = s.first),
          ),
          const SizedBox(height: 16),

          if (_type != LimitType.total) ...[
            Text(
              _type == LimitType.app
                  ? 'BUNDLE ID (e.g. com.tiktok)'
                  : 'CATEGORY (e.g. social, games, video)',
              style: const TextStyle(
                fontSize: 11,
                color: Colors.grey,
                letterSpacing: 0.4,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _targetController,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                isDense: true,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],

          Text(
            'DAILY LIMIT · ${formatHm(Duration(minutes: _minutes.round()))}',
            style: const TextStyle(
              fontSize: 11,
              color: Colors.grey,
              letterSpacing: 0.4,
              fontWeight: FontWeight.w600,
            ),
          ),
          Slider(
            value: _minutes,
            min: 15,
            max: 240,
            divisions: 45,
            label: '${_minutes.round()} min',
            onChanged: (v) => setState(() => _minutes = v),
          ),
          const SizedBox(height: 8),

          const Text(
            'NOTIFY ME AT',
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey,
              letterSpacing: 0.4,
              fontWeight: FontWeight.w600,
            ),
          ),
          for (final pct in [50, 80, 100])
            CheckboxListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              title: Text('$pct% used'),
              value: _notify.contains(pct),
              onChanged: (v) => setState(() {
                if (v ?? false) {
                  _notify.add(pct);
                } else {
                  _notify.remove(pct);
                }
              }),
            ),
          const SizedBox(height: 8),

          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _saving
                      ? null
                      : () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: _saving ? null : _save,
                  child: _saving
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
        ],
      ),
    );
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final notify = _notify.toList()..sort();
    final limit = Limit(
      type: _type,
      targetId: _type == LimitType.total
          ? null
          : _targetController.text.trim(),
      dailyMax: Duration(minutes: _minutes.round()),
      notifyAtPercent: notify,
    );
    await ref.read(addLimitProvider)(limit);
    if (mounted) Navigator.of(context).pop();
  }
}
