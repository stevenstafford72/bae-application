import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:steve_flutter_project/screens/auth/login_screen.dart';
import 'package:steve_flutter_project/screens/auth/signup_screen.dart';
import 'package:steve_flutter_project/screens/home/newuser_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  static const String _supportEmail = 'stevenstafford72@gmail.com'; // swap for your real address

  Future<void> _launchSupportEmail(BuildContext context) async {
    final Uri emailUri = Uri(
      scheme: 'mailto',
      path: _supportEmail,
      query: 'subject=Bae Support Request',
    );

    try {
      final launched = await launchUrl(emailUri);
      if (!launched) throw 'Could not launch email client';
    } catch (e) {
      await Clipboard.setData(const ClipboardData(text: _supportEmail));
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not open email app — address copied to clipboard instead'),
          ),
        );
      }
    }
  }

  void _showContactSupportSheet(BuildContext context) {
    const maroon = Color(0xFF6B2C3E);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Contact Support',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: maroon),
              ),
              const SizedBox(height: 8),
              Text(
                'Have a question or run into an issue? Reach out and we\'ll get back to you.',
                style: TextStyle(fontSize: 14, color: maroon.withOpacity(0.7)),
              ),
              const SizedBox(height: 20),

              InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () async {
                  await Clipboard.setData(const ClipboardData(text: _supportEmail));
                  if (sheetContext.mounted) {
                    ScaffoldMessenger.of(sheetContext).showSnackBar(
                      const SnackBar(content: Text('Email copied to clipboard')),
                    );
                  }
                },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFDF0EC),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.copy, size: 18, color: maroon.withOpacity(0.7)),
                      const SizedBox(width: 10),
                      const Text(
                        _supportEmail,
                        style: TextStyle(color: maroon, fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              ElevatedButton(
                onPressed: () => _launchSupportEmail(sheetContext),
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30.0),
                  ),
                  minimumSize: const Size(double.infinity, 50),
                  backgroundColor: maroon,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Email us'),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    const lavender = Color(0xFFE8879A);
    const peach = Color(0xFFFDF0EC);
    const deepPlum = Color(0xFF6B2C3E);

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
                    MaterialPageRoute(builder: (context) => const SignupScreen()),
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

                // Text(
                //   'Or sign in with',
                //   style: TextStyle(fontSize: 12, color: deepPlum.withOpacity(0.7)),
                // ),
                // const SizedBox(height: 12),

                // Row(
                //   mainAxisAlignment: MainAxisAlignment.center,
                //   children: [
                //     ElevatedButton.icon(
                //       onPressed: () {
                //         // Apple Login Logic Here
                //       },
                //       icon: const Icon(Icons.apple),
                //       label: const Text('Apple'),
                //       style: ElevatedButton.styleFrom(
                //         backgroundColor: Colors.black,
                //         foregroundColor: Colors.white,
                //       ),
                //     ),
                //     const SizedBox(width: 12),
                //     ElevatedButton.icon(
                //       onPressed: () {
                //         // Google Login Logic Here
                //       },
                //       icon: const Icon(Icons.g_mobiledata),
                //       label: const Text('Google'),
                //       style: ElevatedButton.styleFrom(
                //         backgroundColor: Colors.white,
                //         foregroundColor: Colors.black,
                //       ),
                //     ),
                //   ],
                // ),
                // const SizedBox(height: 20),

                GestureDetector(
                  onTap: () => _showContactSupportSheet(context),
                  child: Text(
                    'Need help? Contact Support',
                    style: TextStyle(
                      fontSize: 12,
                      color: deepPlum.withOpacity(0.6),
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
                const SizedBox(height: 200),
              ],
            ),
          ),
        ),
      ),
    );
  }
}