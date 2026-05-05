/// Formats a [Duration] as `Xh Ym` (or `Ym` if under an hour).
String formatHm(Duration d) {
  final h = d.inHours;
  final m = d.inMinutes - h * 60;
  if (h == 0) return '${m}m';
  return '${h}h ${m}m';
}
