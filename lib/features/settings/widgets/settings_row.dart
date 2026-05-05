import 'package:flutter/material.dart';

class SettingsRow extends StatelessWidget {
  const SettingsRow({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.label,
    this.value,
    this.trailing,
    this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final String? value;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: iconColor,
          borderRadius: BorderRadius.circular(7),
        ),
        child: Icon(icon, size: 18, color: Colors.white),
      ),
      title: Text(label, style: const TextStyle(fontSize: 14)),
      trailing: trailing ??
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (value != null)
                Text(
                  value!,
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
              if (onTap != null)
                const Icon(Icons.chevron_right, color: Colors.grey),
            ],
          ),
    );
  }
}

class SettingsSectionHeader extends StatelessWidget {
  const SettingsSectionHeader(this.label, {super.key});
  final String label;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 6),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            color: Colors.grey,
            letterSpacing: 0.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
}

class SettingsGroup extends StatelessWidget {
  const SettingsGroup({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      if (i > 0) rows.add(const Divider(height: 1, indent: 60));
      rows.add(children[i]);
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Card(
        margin: EdgeInsets.zero,
        child: Column(children: rows),
      ),
    );
  }
}

class SettingsStatusBadge extends StatelessWidget {
  const SettingsStatusBadge.on({super.key})
      : _label = 'on',
        _bg = const Color(0x2627AE60),
        _fg = const Color(0xFF1E7E3A);
  const SettingsStatusBadge.off({super.key})
      : _label = 'off',
        _bg = const Color(0x26C0392B),
        _fg = const Color(0xFFC0392B);
  const SettingsStatusBadge.warn({super.key})
      : _label = 'setup',
        _bg = const Color(0x26F5A623),
        _fg = const Color(0xFFB8731A);

  final String _label;
  final Color _bg;
  final Color _fg;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: _bg,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          _label.toUpperCase(),
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: _fg,
            letterSpacing: 0.3,
          ),
        ),
      );
}
