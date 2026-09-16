import 'package:flutter/material.dart';
import 'package:steve_flutter_project/screens/auth/login_screen.dart';
import 'package:steve_flutter_project/screens/welcome/welcome_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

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
        
        ),
        title: const Text(
          'Welcome to Bae',
          style: TextStyle(color: maroon, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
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
                'Time to Connect!',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: maroon),
              ),
              const SizedBox(height: 12),
              Text(
                'Pair with your partner to start sharing your moments together.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 15, color: maroon.withOpacity(0.7)),
              ),

              const Spacer(),

              ElevatedButton(
                onPressed: ()  {
                   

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

                ElevatedButton(
                onPressed: ()  {
                   

                  // Pair with partner logic goes here later
                },
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30.0),                        
                  ),
                  minimumSize: const Size(double.infinity, 50),
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.black,
             
                ),
                child: const Text('Demo Mode'),
              ),
              const SizedBox(height: 24),

                TextButton(
                onPressed: () async{
                  await Supabase.instance.client.auth.signOut();
                  if (!context.mounted) return;
                  Navigator.pushAndRemoveUntil(context, 
                  MaterialPageRoute(builder: (context) => const WelcomeScreen()), (route) => false);

                },
                child: const Text('Log Out'),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}