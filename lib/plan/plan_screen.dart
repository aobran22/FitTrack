import 'package:flutter/material.dart';

/// Ekran tjednog plana treninga (epik Planiranje treninga).
class PlanScreen extends StatelessWidget {
  const PlanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tjedni plan')),
      body: const Center(child: Text('Tjedni plan još nije izrađen.')),
    );
  }
}
