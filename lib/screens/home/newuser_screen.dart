import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:steve_flutter_project/screens/home/home_screen.dart';
import 'package:steve_flutter_project/screens/welcome/welcome_screen.dart';
import 'package:steve_flutter_project/services/pairing_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class NewUserScreen extends StatefulWidget {
  const NewUserScreen({super.key});

  @override
  State<NewUserScreen> createState() => _NewUserScreenState();
}

class _NewUserScreenState extends State<NewUserScreen> {
  bool _isFetchingCode = false;
  bool _isCheckingStatus = true;

  @override
  void initState() {
    super.initState();
    _checkPairingStatus();
  }

  Future<void> _checkPairingStatus() async {
    final paired = await PairingService.isPaired();

    if (!mounted) return;

    if (paired) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const HomeScreen()),
        (route) => false,
      );
    } else {
      setState(() => _isCheckingStatus = false);
    }
  }

  Future<void> _openPairingFlow() async {
    final currentUser = Supabase.instance.client.auth.currentUser;

    if (currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('You need to be logged in to pair.')),
      );
      return;
    }

    setState(() => _isFetchingCode = true);

    try {
      final myCode = await Supabase.instance.client.rpc('get_my_pairing_code') as String;

      if (!mounted) return;
      _showPairingSheet(context, myCode);
    } on PostgrestException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not load your code: ${e.message}')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('DEBUG: $e')),
      );
    } finally {
      if (mounted) setState(() => _isFetchingCode = false);
    }
  }

  void _showPairingSheet(BuildContext context, String myCode) {
    const maroon = Color(0xFF6B2C3E);
    const cream = Color(0xFFFDF0EC);

    final codeController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      isDismissible: true,
      enableDrag: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        bool isPairing = false;

        return StatefulBuilder(
          builder: (sheetContext, setSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 24,
                right: 24,
                top: 16,
                bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Pair with your partner',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: maroon),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(sheetContext),
                        icon: Icon(Icons.close, color: maroon.withValues(alpha: 0.7)),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Share your code with your partner, or enter theirs below to connect.',
                    style: TextStyle(fontSize: 14, color: maroon.withValues(alpha: 0.7)),
                  ),
                  const SizedBox(height: 20),

                  Text('Your code', style: TextStyle(color: maroon.withValues(alpha: 0.7), fontSize: 13)),
                  const SizedBox(height: 6),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      color: cream,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      myCode,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 4,
                        color: maroon,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            SharePlus.instance.share(
                              ShareParams(
                                text: 'Join me on Bae! Use my pairing code $myCode to connect. Download: [app link here]',
                              ),
                            );
                          },
                          icon: Icon(Icons.share, color: maroon, size: 18),
                          label: Text('Share', style: TextStyle(color: maroon)),
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: maroon.withValues(alpha: 0.3)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            await Clipboard.setData(ClipboardData(text: myCode));
                            if (sheetContext.mounted) {
                              ScaffoldMessenger.of(sheetContext).showSnackBar(
                                const SnackBar(content: Text('Code copied to clipboard')),
                              );
                            }
                          },
                          icon: Icon(Icons.copy, color: maroon, size: 18),
                          label: Text('Copy', style: TextStyle(color: maroon)),
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: maroon.withValues(alpha: 0.3)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),
                  Divider(color: maroon.withValues(alpha: 0.2)),
                  const SizedBox(height: 16),

                  Text('Have a code?', style: TextStyle(color: maroon.withValues(alpha: 0.7), fontSize: 13)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: codeController,
                    textCapitalization: TextCapitalization.characters,
                    decoration: InputDecoration(
                      labelText: 'Enter partner\'s code',
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(color: maroon.withValues(alpha: 0.3)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  ElevatedButton(
                    onPressed: isPairing
                        ? null
                        : () async {
                            final enteredCode = codeController.text.trim().toUpperCase();
                            if (enteredCode.isEmpty) return;

                            setSheetState(() => isPairing = true);

                            try {
                              await Supabase.instance.client.rpc(
                                'pair_with_code',
                                params: {'code': enteredCode},
                              );

                              if (!sheetContext.mounted) return;
                              Navigator.pop(sheetContext);

                              if (!mounted) return;
                              Navigator.pushAndRemoveUntil(
                                context,
                                MaterialPageRoute(builder: (context) => const HomeScreen()),
                                (route) => false,
                              );
                            } on PostgrestException catch (e) {
                              setSheetState(() => isPairing = false);
                              if (!sheetContext.mounted) return;
                              ScaffoldMessenger.of(sheetContext).showSnackBar(
                                SnackBar(content: Text(e.message)),
                              );
                            } catch (e) {
                              setSheetState(() => isPairing = false);
                              if (!sheetContext.mounted) return;
                              ScaffoldMessenger.of(sheetContext).showSnackBar(
                                const SnackBar(content: Text('Something went wrong. Please try again.')),
                              );
                            }
                          },
                    style: ElevatedButton.styleFrom(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30.0)),
                      minimumSize: const Size(double.infinity, 50),
                      backgroundColor: maroon,
                      foregroundColor: Colors.white,
                    ),
                    child: isPairing
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                          )
                        : const Text('Pair'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    const rose = Color(0xFFE8879A);
    const cream = Color(0xFFFDF0EC);
    const maroon = Color(0xFF6B2C3E);

    if (_isCheckingStatus) {
      return Scaffold(
        backgroundColor: cream,
        body: const Center(
          child: CircularProgressIndicator(color: maroon),
        ),
      );
    }

    return Scaffold(
      backgroundColor: cream,
      appBar: AppBar(
        backgroundColor: cream,
        elevation: 0,
        leading: const Padding(
          padding: EdgeInsets.all(8.0),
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
                style: TextStyle(fontSize: 15, color: maroon.withValues(alpha: 0.7)),
              ),

              const Spacer(),

              ElevatedButton(
                onPressed: _isFetchingCode ? null : _openPairingFlow,
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30.0),
                  ),
                  minimumSize: const Size(double.infinity, 50),
                  backgroundColor: rose,
                  foregroundColor: Colors.white,
                ),
                child: _isFetchingCode
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                      )
                    : const Text('Pair with Partner'),
              ),
              const SizedBox(height: 24),

              ElevatedButton(
                onPressed: () {
                  // Demo mode logic goes here later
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
                onPressed: () async {
                  await Supabase.instance.client.auth.signOut();
                  if (!context.mounted) return;
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (context) => const WelcomeScreen()),
                    (route) => false,
                  );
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