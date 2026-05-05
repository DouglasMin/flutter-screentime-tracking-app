import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';

class BrainrotApp extends StatelessWidget {
  const BrainrotApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Brainrot',
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      home: Scaffold(
        appBar: AppBar(title: const Text('Brainrot')),
        body: const Center(child: Text('Hello, brain.')),
      ),
    );
  }
}
