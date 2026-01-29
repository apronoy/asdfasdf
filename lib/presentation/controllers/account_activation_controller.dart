import 'package:get/get.dart';
import 'package:flutter/material.dart';
import '../../../../core/services/auth_service.dart';

class AccountActivationController extends GetxController {
  final List<TextEditingController> controllers = List.generate(
    6,
    (_) => TextEditingController(),
  );
  final List<FocusNode> focusNodes = List.generate(6, (_) => FocusNode());
  final List<String> previousValues = List.generate(6, (_) => '');
  final AuthService _authService = AuthService();

  var isLoading = false.obs;

  String get otpCode => controllers.map((e) => e.text).join();

  @override
  void onInit() {
    super.onInit();
    for (int i = 0; i < controllers.length; i++) {
      controllers[i].addListener(() => onTextChanged(i));
    }
  }

  @override
  void onClose() {
    for (var c in controllers) c.dispose();
    for (var f in focusNodes) f.dispose();
    super.onClose();
  }

  void onTextChanged(int index) {
    final currentValue = controllers[index].text;
    final previousValue = previousValues[index];

    if (currentValue.isEmpty && previousValue.isNotEmpty && index > 0) {
      focusNodes[index - 1].requestFocus();
    } else if (currentValue.isNotEmpty && previousValue.isEmpty) {
      if (index < 5) {
        focusNodes[index + 1].requestFocus();
      } else {
        focusNodes[index].unfocus();
        if (otpCode.length == 6) verifyCode(""); // will be passed from view
      }
    }
    previousValues[index] = currentValue;
    update();
  }

  Future<void> verifyCode(String email) async {
    if (isLoading.value) return;
    isLoading.value = true;
    try {
      final result = await _authService.accountActivation(
        email: email,
        code: otpCode,
      );
      if (result.success) {
        Get.snackbar("Success", "Account activated successfully");
        Get.offAllNamed('/login');
      } else {
        Get.snackbar("Error", result.message ?? "Activation failed");
      }
    } finally {
      isLoading.value = false;
    }
  }
}
