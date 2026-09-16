import 'package:flutter/material.dart';
import 'package:steve_flutter_project/screens/auth/login_screen.dart';
import 'package:steve_flutter_project/screens/auth/signup_screen.dart';
import 'package:steve_flutter_project/screens/home/newuser_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const lavender = Color(0xFFE8879A); // soft dusty rose (replaces the teal)
    const peach = Color(0xFFFDF0EC); // warm pale off-white (replaces the mint)
    const deepPlum = Color(0xFF6B2C3E); // deep plum (replaces navy — still dark/grounding, just warm instead of cool)


    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
      begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [lavender, peach],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                // Logo placeholder — see explanation below
                const Icon(Icons.favorite, size: 60, color: deepPlum),
                const SizedBox(height: 16),

                const Text(
                  'Welcome!',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: deepPlum),
                ),
                const SizedBox(height: 8),
                Text(
                  'Stay close, no matter the distance',
                  style: TextStyle(fontSize: 14, color: deepPlum.withOpacity(0.7)),
                ),
                const SizedBox(height: 32),

                ElevatedButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const NewUserScreen()),
                  ),
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30.0),
                    ),
                    minimumSize: const Size(double.infinity, 50),
                    backgroundColor: deepPlum,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Create Account'),
                ),
                const SizedBox(height: 12),

                ElevatedButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const LoginScreen()),
                  ),
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30.0),
                    ),
                    minimumSize: const Size(double.infinity, 50),
                    backgroundColor: Colors.white,
                    foregroundColor: deepPlum,
                  ),
                  child: const Text('Login'),
                ),
                const SizedBox(height: 20),

                Text(
                  'Or sign in with',
                  style: TextStyle(fontSize: 12, color: deepPlum.withOpacity(0.7)),
                ),
                const SizedBox(height: 12),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ElevatedButton.icon(
                      onPressed: () {
                        // Apple Login Logic Here
                      },
                      icon: const Icon(Icons.apple),
                      label: const Text('Apple'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        foregroundColor: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton.icon(
                      onPressed: () {
                        // Google Login Logic Here
                      },
                      icon: const Icon(Icons.g_mobiledata),
                      label: const Text('Google'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.black,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}