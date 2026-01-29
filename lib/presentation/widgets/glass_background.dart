import 'dart:ui';
import 'package:flutter/material.dart';

class GlassBackground extends StatelessWidget {
  final Widget child;

  const GlassBackground({Key? key, required this.child}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // 🔹 Base gradient background
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF14092D), Color(0xFF0B1A2F)],
            ),
          ),
        ),

        // 🔵 Bottom glow
        Positioned(
          top: 20,
          left: 10,
          bottom: -650,
          right: -180,
          child: Container(
            width: 720,
            height: 1920,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                radius: .95,
                colors: [
                  Color(0xFF117F9B).withValues(alpha: 0.35),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),

        // 🟣 Top glow
        Positioned(
          top: -250,
          left: -150,
          child: Container(
            width: 520,
            height: 550,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                radius: .8,
                colors: [
                  Color(0xFF42175F).withValues(alpha: 0.15),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),

        // 🟣 Middle-right glow (same color as top)
        Positioned(
          top: MediaQuery.of(context).size.height * 0.28,
          right: -180,
          child: Container(
            width: 480,
            height: 280,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                radius: .65,
                colors: [
                  Color(0xFF42175F).withValues(alpha: 0.25),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),

        // 🌫️ Soft glass blur layer
        BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
          child: Container(color: Colors.black.withValues(alpha: 0.02)),
        ),

        // 🔹 Your page content
        child,
      ],
    );
  }
}
