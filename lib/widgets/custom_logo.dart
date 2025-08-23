import 'package:flutter/material.dart';

class CustomLogo extends StatefulWidget {
  const CustomLogo({super.key});

  @override
  _CustomLogoState createState() => _CustomLogoState();
}

class _CustomLogoState extends State<CustomLogo> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation1;
  late Animation<double> _animation2;
  late Animation<double> _animation3;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 5),
      vsync: this,
    )..repeat(reverse: true);

    _animation1 = Tween<double>(begin: -12, end: 12).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    _animation2 = Tween<double>(begin: 20, end: -20).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    _animation3 = Tween<double>(begin: -18, end: 18).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _buildCircleAvatar(double left, double top, Color color, List<Color> gradientColors) {
    return Positioned(
      left: left,
      top: top,
      child: CircleAvatar(
        radius: 50,
        backgroundColor: color.withOpacity(0.7),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: gradientColors,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.3),
                blurRadius: 30,
                spreadRadius: 5,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 140,
      height: 140,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Stack(
            clipBehavior: Clip.none,
            children: [
              _buildCircleAvatar(
                _animation1.value,
                _animation1.value,
                Colors.blueAccent,
                [const Color(0xFF80D8FF), const Color(0xFF1A73E8)],
              ),
              _buildCircleAvatar(
                _animation2.value + 30,
                _animation2.value + 30,
                Colors.pinkAccent,
                [const Color(0xFFFFE3D8), const Color(0xFFD81B60)],
              ),
              _buildCircleAvatar(
                _animation3.value + 60,
                _animation3.value + 60,
                Colors.greenAccent,
                [const Color(0xFFBFDCE5), const Color(0xFF00C853)],
              ),
            ],
          );
        },
      ),
    );
  }
}
