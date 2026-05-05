import 'package:flutter/material.dart';

class AppDetailPage extends StatelessWidget {
  const AppDetailPage({super.key, required this.bundleId});

  final String bundleId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(bundleId)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'App detail for $bundleId\n\n(chart + sessions list lands when '
            'real per-app data is wired up in Phase 9 / 12)',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.grey),
          ),
        ),
      ),
    );
  }
}
