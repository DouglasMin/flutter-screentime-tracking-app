import 'package:flutter/material.dart';

import '../../../domain/brainrot_level.dart';

class CharacterHero extends StatelessWidget {
  const CharacterHero({super.key, required this.level});

  final BrainrotLevel level;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(level.emoji, style: const TextStyle(fontSize: 110)),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF3CD),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            'LEVEL ${level.index} · ${level.displayName.toUpperCase()}',
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: Color(0xFF8A6300),
            ),
          ),
        ),
      ],
    );
  }
}
