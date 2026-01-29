import 'package:Z99/presentation/widgets/glass_background.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../theams/app_color.dart';
import '../../../widgets/custom_button.dart';
import '../../../widgets/custom_input_widget.dart';
import 'otp_verify_view.dart';
import '../../../../core/services/auth_service.dart';

/// Simple GetX controller for this screen
class ResetPasswordController extends GetxController {
  final emailController = TextEditingController();
  final AuthService _authService = AuthService();
  var isLoading = false.obs;

  void sendCode() async {
    if (emailController.text.isEmpty) {
      Get.snackbar("Error", "Please enter your email");
      return;
    }

    if (!GetUtils.isEmail(emailController.text)) {
      Get.snackbar("Error", "Please enter a valid email");
      return;
    }

    isLoading.value = true;
    final result = await _authService.forgotPassword(
      email: emailController.text.trim(),
    );
    isLoading.value = false;

    if (result.success) {
      Get.snackbar("Success", result.data?['message'] ?? "Reset link sent");
      Get.to(() => OtpVerifyView(email: emailController.text));
    } else {
      Get.snackbar("Error", result.message ?? "Failed to send reset link");
    }
  }
}

class ResetPasswordView extends StatelessWidget {
  ResetPasswordView({super.key});

  // Instantiate the controller
  final ResetPasswordController controller = Get.put(ResetPasswordController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: GlassBackground(
        child: SafeArea(
          child: Stack(
            children: [
              AnimatedPositioned(
                duration: Duration(milliseconds: 200),
                curve: Curves.easeIn,
                top: 100,
                left: 0,
                right: 0,
                bottom: 0,
                child: ListView(
                  padding: EdgeInsets.symmetric(horizontal: 30.w),
                  children: [
                    SizedBox(height: 20.h),
                    Text(
                      'Forget Password',
                      style: GoogleFonts.inter(
                        color: Colors.white,
                        fontSize: 30,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.20,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 5.h),
                    Center(
                      child: Text(
                        'Enter your email or phone number to \n receive the verification code and secure \n your access.',
                        style: GoogleFonts.inter(
                          color: Colors.grey,
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          letterSpacing: 0.70,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    SizedBox(height: 65.h),
                    Text(
                      'Email Address',
                      style: GoogleFonts.inter(
                        color: Colors.white,
                        fontSize: 16,
                      ),
                      textAlign: TextAlign.left,
                    ),
                    SizedBox(height: 15.h),
                    CustomInputWidget(
                      backgroundColor: Colors.transparent,
                      height: 44.h,
                      borderRadius: 12,
                      hintText: 'name@email.com',
                      hintTextColor: Colors.white30,
                      fontSize: 12.sp,
                      leading: false,
                      horizontal: 12.w,
                      vertical: 10.h,
                      glassEffect: true,
                      borderColor: AppColor.blueLiteColor,
                      borderWidth: 1.0,
                      textEditingController: controller.emailController,
                      onChanged: (String value) {},
                    ),
                    SizedBox(height: 75.h),
                    Obx(
                      () => CustomButton(
                        title: controller.isLoading.value
                            ? 'Sending...'
                            : 'Send code',
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w700,
                        radius: 14.r,
                        // height: 46.h,
                        onPress: () async {
                          controller.sendCode();
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
