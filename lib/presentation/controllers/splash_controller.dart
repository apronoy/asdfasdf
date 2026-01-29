import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/routes/app_pages.dart';
import '../../core/services/auth_service.dart';
import 'user_controller.dart';

class SplashController extends GetxController
    with GetSingleTickerProviderStateMixin {
  late AnimationController animationController;

  @override
  void onInit() {
    super.onInit();

    animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );

    animationController.forward();
    _navigateNext();
  }

  Future<void> _navigateNext() async {
    // Reduced delay for a faster "Direct" entry feel
    await Future.delayed(const Duration(seconds: 1));

    final authService = AuthService();
    final hasSession = await authService.hasToken();

    if (hasSession) {
      // Refresh profile in background, don't await to avoid blocking UI
      Get.find<UserController>().fetchUserProfile();
      Get.offAllNamed(Routes.CurvedBottomNavWidget);
    } else {
      Get.offAllNamed(Routes.LOGIN);
    }
  }

  @override
  void onClose() {
    animationController.dispose();
    super.onClose();
  }
}
