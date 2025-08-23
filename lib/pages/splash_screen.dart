import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'login_page.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _opacityAnimation;
  late Animation<Offset> _slideAnimation;

  bool showText = false;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      duration: const Duration(seconds: 4),
      vsync: this,
    )..forward();

    _opacityAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    _slideAnimation = Tween<Offset>(begin: const Offset(0, 0.2), end: Offset.zero).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );

    // Delay the appearance of the text after the Lottie animation finishes
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        setState(() {
          showText = true;
        });
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (context) => const LoginPage()),
            );
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC), // Set the background color
      body: Stack(
        children: [
          // Full-screen Lottie animation, centered with BoxFit.contain
          Center(
            child: Lottie.network(
              'https://lottie.host/51fe36bf-ec13-4e0f-8788-ad0a5249c968/f9U3AUP8Np.json',
              fit: BoxFit.contain,
              controller: _controller,
              width: MediaQuery.of(context).size.width,
              height: MediaQuery.of(context).size.height * 0.6, // Take 60% of the screen height
              onLoaded: (composition) {
                _controller.duration = composition.duration;
                _controller.forward();
              },
            ),
          ),










          // Animated "MEDBOT" text that appears under the animation
          // if (showText)
          //   Positioned(
          //     bottom: MediaQuery.of(context).size.height * 0.25,
          //     left: 0,
          //     right: 0,
          //     child: SlideTransition(
          //       position: _slideAnimation,
          //       child: FadeTransition(
          //         opacity: _opacityAnimation,
          //         child: Text(
          //           'MEDBOT',
          //           textAlign: TextAlign.center,
          //           style: TextStyle(
          //             fontSize: 42,
          //             fontWeight: FontWeight.bold,
          //             color: const Color(0xFF03334D), // Updated text color
          //             letterSpacing: 2.5,
          //             shadows: [
          //               Shadow(
          //                 blurRadius: 15.0,
          //                 color: Colors.cyanAccent.withOpacity(0.8),
          //                 offset: const Offset(0, 0),
          //               ),
          //             ],
          //           ),
          //         ),
          //       ),
          //     ),
          //   ),
        ],
      ),
    );
  }
}
