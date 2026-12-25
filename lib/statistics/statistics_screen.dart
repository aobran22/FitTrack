import 'package:flutter/material.dart';

/// Ekran statistike napretka (epik Statistika napretka).
class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Statistika')),
      body: const Center(child: Text('Statistika još nije izrađena.')),
    );
  }
}
