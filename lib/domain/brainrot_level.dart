enum BrainrotLevel {
  sharp(displayName: 'Sharp', emoji: '🤩'),
  healthy(displayName: 'Healthy', emoji: '😊'),
  neutral(displayName: 'Neutral', emoji: '😐'),
  rotting(displayName: 'Rotting', emoji: '😩'),
  cooked(displayName: 'Cooked', emoji: '🤯');

  const BrainrotLevel({required this.displayName, required this.emoji});

  final String displayName;
  final String emoji;
}
