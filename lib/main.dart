import 'package:flutter/material.dart';
import 'screens/welcome/animation_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';


void main() {
  WidgetsFlutterBinding.ensureInitialized();
  Supabase.initialize(
    url: 'https://snilfrxiywkruvrocley.supabase.co', // Replace with your Supabase project URL
    anonKey: 'sb_publishable_EzJfe-hf_o0G9zk9fUe-1g_MpiXqzrG', // Replace with your Supabase anon key
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bae App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.pink),
      ),
      home: const AnimationScreen(),
    );
  }
}

