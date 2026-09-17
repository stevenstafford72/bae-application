import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:steve_flutter_project/screens/welcome/welcome_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:steve_flutter_project/widgets/home_bottom_nav.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _partnerName = '...';
  int _selectedTabIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadPartnerName();
  }

  Future<void> _loadPartnerName() async {
    try {
      final result = await Supabase.instance.client.rpc('get_partner_name');

      if (!mounted) return;

      setState(() {
        _partnerName = (result as String?) ?? 'Partner';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _partnerName = 'Partner');
    }
  }

  @override
  Widget build(BuildContext context) {
    const cream = Color(0xFFFDF0EC);
    const maroon = Color(0xFF6B2C3E);

    return Scaffold(
      backgroundColor: cream,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 8),

              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(30),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.3),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white.withOpacity(0.5)),
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.settings, color: maroon, size: 20),
                          onPressed: () async {
                            await Supabase.instance.client.auth.signOut();
                            if (!context.mounted) return;
                            Navigator.pushAndRemoveUntil(
                              context,
                              MaterialPageRoute(builder: (context) => const WelcomeScreen()),
                              (route) => false,
                            );
                          },
                        ),
                      ),
                    ),
                  ),

                  Expanded(
                    child: Text(
                      _partnerName,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: maroon,
                      ),
                    ),
                  ),

                  ClipRRect(
                    borderRadius: BorderRadius.circular(30),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.3),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white.withOpacity(0.5)),
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.notifications_none, color: maroon, size: 20),
                          onPressed: () {
                            // Notifications — built later
                          },
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 40),

              const Expanded(
                child: Center(
                  child: Text(
                    'Home content goes here',
                    style: TextStyle(color: maroon, fontSize: 14),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              HomeBottomNav(
                selectedIndex: _selectedTabIndex,
                onTabSelected: (index) {
                  setState(() => _selectedTabIndex = index);
                },
                onCameraTap: () {
                  // Camera logic comes later
                },
              ),

              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}