import 'package:flutter/cupertino.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:get/get_rx/src/rx_types/rx_types.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';
import '../../../core/routes/app_pages.dart';
import '../../../core/services/auth_service.dart';

class SignUpController extends GetxController {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmedpasswordController = TextEditingController();

  var isRemembered = false.obs;

  final AuthService _authService = AuthService();
  var isLoading = false.obs;

  Future<void> register() async {
    print("DEBUG: Register called"); // Debug log

    if (nameController.text.isEmpty ||
        emailController.text.isEmpty ||
        passwordController.text.isEmpty ||
        confirmedpasswordController.text.isEmpty) {
      Get.snackbar("Error", "All fields are required");
      return;
    }

    if (!isRemembered.value) {
      Get.snackbar("Error", "Please accept Terms & Privacy Policy");
      return;
    }

    if (passwordController.text != confirmedpasswordController.text) {
      Get.snackbar("Error", "Passwords do not match");
      return;
    }

    isLoading.value = true;
    print("DEBUG: Sending request with:"); // Debug log
    print("Username (Name): ${nameController.text}");
    print("Email: ${emailController.text}");
    print("Password: ${passwordController.text}");
    print("Confirm Password: ${confirmedpasswordController.text}");

    try {
      final result = await _authService.register(
        name: nameController.text,
        email: emailController.text,
        password: passwordController.text,
        conpassword: confirmedpasswordController.text,
      );

      isLoading.value = false;

      if (result.success) {
        print("DEBUG: Registration successful: ${result.data?.message}");
        Get.snackbar(
          "Success",
          result.data?.message ?? "Registration Successful",
        );
        // Navigate to ACTIVATION view with email
        Get.toNamed(Routes.ACTIVATION, arguments: emailController.text);
      } else {
        print("DEBUG: Registration failed: ${result.message}");
        Get.snackbar("Error", result.message ?? "Registration failed");
      }
    } catch (e) {
      isLoading.value = false;
      print("DEBUG: Exception during registration: $e");
      Get.snackbar("Error", "An unexpected error occurred");
    }
  }
}
