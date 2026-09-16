import 'package:flutter/material.dart';

class NewUserScreen extends StatelessWidget {
  const NewUserScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const rose = Color(0xFFE8879A);
    const cream = Color(0xFFFDF0EC);
    const maroon = Color(0xFF6B2C3E);

    return Scaffold(
      backgroundColor: cream,
      appBar: AppBar(
        backgroundColor: cream,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: CircleAvatar(
            backgroundColor: Colors.white,
            child: Icon(Icons.person, color: maroon),
          ),
        ),
        title: const Text(
          'Welcome to Bae',
          style: TextStyle(color: maroon, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Icon(Icons.notifications_none, color: maroon),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            children: [
              const SizedBox(height: 60),

              Icon(Icons.person_add_alt_1, size: 70, color: maroon),

              const SizedBox(height: 24),

              const Text(
                'Status Single',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: maroon),
              ),
              const SizedBox(height: 12),
              Text(
                'This is the default view when a user is not connected with a partner',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 15, color: maroon.withOpacity(0.7)),
              ),

              const Spacer(),

              ElevatedButton(
                onPressed: () {
                  // Pair with partner logic goes here later
                },
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30.0),
                  ),
                  minimumSize: const Size(double.infinity, 50),
                  backgroundColor: rose,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Pair with Partner'),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}