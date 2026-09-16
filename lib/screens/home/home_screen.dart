import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const rose = Color(0xFFE8879A);
    const cream = Color(0xFFFDF0EC);
    const maroon = Color(0xFF6B2C3E);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [rose, cream],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.favorite, size: 60, color: maroon),
                const SizedBox(height: 16),
                const Text(
                  'Home',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: maroon),
                ),
                const SizedBox(height: 8),
                Text(
                  'You\'re in — this is just a placeholder for now.',
                  style: TextStyle(fontSize: 14, color: maroon.withOpacity(0.7)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}