import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../theams/app_color.dart';
import '../../controllers/splash_controller.dart';

class SplashView extends StatelessWidget {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(SplashController());

    return Scaffold(
      backgroundColor: AppColor.getBackgroundColor(context),
      body: Stack(
        children: [
          /// 🔹 Background Image
          Positioned.fill(
            child: Image.asset('assets/image/splash.jpg', fit: BoxFit.cover),
          ),

          /// 🔹 Center Logo / Image
          Center(
            child: Image.asset(
              'assets/image/logos.png', // <-- your center image
              width: 180, // adjust as needed
              height: 180,
              fit: BoxFit.contain,
            ),
          ),
        ],
      ),
    );
  }
}
