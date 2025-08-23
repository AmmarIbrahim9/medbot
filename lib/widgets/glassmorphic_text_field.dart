import 'package:flutter/material.dart';

class GlassmorphicTextField extends StatelessWidget {
  final String labelText;
  final bool obscureText;
  final TextEditingController? controller;
  final Widget? suffixIcon; // New property for the suffix icon

  const GlassmorphicTextField({
    super.key,
    required this.labelText,
    this.obscureText = false,
    this.controller,
    this.suffixIcon, // Initialize the suffixIcon property
  });

  // Styles for label and text fields
  static const TextStyle labelStyle = TextStyle(fontSize: 18, color: Colors.black87);
  static const TextStyle textStyle = TextStyle(fontSize: 18, color: Colors.black87);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15), // Slightly increased opacity
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.white.withOpacity(0.3), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 15,
            spreadRadius: 3,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(15),
        child: TextField(
          controller: controller,
          obscureText: obscureText,
          style: textStyle,
          decoration: InputDecoration(
            labelText: labelText,
            labelStyle: labelStyle,
            border: InputBorder.none, // Remove the default border
            filled: true,
            fillColor: Colors.transparent,
            contentPadding: const EdgeInsets.symmetric(vertical: 15),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Colors.white, width: 0.3),
            ),
            suffixIcon: suffixIcon, // Add the suffix icon to the InputDecoration
          ),
        ),
      ),
    );
  }
}
