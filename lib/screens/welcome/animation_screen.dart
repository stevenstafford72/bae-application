import 'package:flutter/material.dart';
import 'package:dotlottie_flutter/dotlottie_flutter.dart';
import 'package:steve_flutter_project/screens/welcome/welcome_screen.dart';

class AnimationScreen extends StatefulWidget {
  const AnimationScreen({super.key});

  @override
  State<AnimationScreen> createState() => _AnimationScreenState();
}

class _AnimationScreenState extends State<AnimationScreen> {
  bool _hasNavigated = false;

  void _onLottieReady(DotLottieViewController controller) {
    // Only start the countdown once the native player confirms it's
    // actually initialized — avoids disposing it mid-init.
    Future.delayed(const Duration(milliseconds: 3200), () {
      if (mounted && !_hasNavigated) {
        _hasNavigated = true;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const WelcomeScreen()),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SizedBox(
          width: 300,
          height: 300,
          child: DotLottieView(
            sourceType: 'url',
            source:
                'https://lottie.host/0fe88504-2dde-43b0-9835-bd90bc98a5ca/9I53leu8OA.json',
            autoplay: true,
            loop: false,
            onViewCreated: _onLottieReady,
          ),
        ),
      ),
    );
  }
}