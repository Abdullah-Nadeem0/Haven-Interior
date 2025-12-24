import 'package:flutter/material.dart';
import 'package:testtt/onboard.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _sizeAnimation;

  late AnimationController _dotsController;
  String loadingText = "Loading";

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );

    _sizeAnimation = Tween<double>(
      begin: 100.0,
      end: 700.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    _controller.forward();

    _dotsController =
        AnimationController(
            vsync: this,
            duration: const Duration(milliseconds: 800),
          )
          ..addListener(() {
            setState(() {
              int dotCount = (_dotsController.value * 4).floor() % 4;
              loadingText = "Loading" + "." * dotCount;
            });
          })
          ..repeat();

    Future.delayed(const Duration(seconds: 4), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const OnboardingScreen()),
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _dotsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 249, 246, 229),

      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedBuilder(
              animation: _sizeAnimation,
              builder: (context, child) {
                return SizedBox(
                  height: _sizeAnimation.value,
                  width: _sizeAnimation.value,
                  child: Image.asset(
                    'assets/images/haven_logo.png',
                    fit: BoxFit.contain,
                  ),
                );
              },
            ),
            const SizedBox(height: 40),
            Text(
              loadingText,
              style: const TextStyle(
                fontSize: 20,
                color: Color.fromARGB(255, 47, 79, 47),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
