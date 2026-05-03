import 'package:flutter/material.dart';

class BrainrotApp extends StatelessWidget {
  const BrainrotApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Brainrot',
      home: Scaffold(
        appBar: AppBar(title: const Text('Brainrot')),
        body: const Center(child: Text('Hello, brain.')),
      ),
    );
  }
}
