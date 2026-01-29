import 'package:Z99/presentation/widgets/glass_background.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../theams/app_color.dart';
import '../../../widgets/custom_button.dart';
import '../../../widgets/custom_input_widget.dart';

import '../login/login_screen.dart';
import '../../../../core/services/auth_service.dart';

/// Controller
class ForgetPasswordController extends GetxController {
  var isPasswordHidden = true.obs;
  var isConfirmPasswordHidden = true.obs;
  final AuthService _authService = AuthService();
  var isLoading = false.obs;

  Future<void> resetPassword(
    String email,
    String code,
    String password,
    String confirmPassword,
  ) async {
    if (password.isEmpty || confirmPassword.isEmpty) {
      Get.snackbar("Error", "Please enter password");
      return;
    }

    if (password != confirmPassword) {
      Get.snackbar("Error", "Passwords do not match");
      return;
    }

    isLoading.value = true;
    final result = await _authService.resetPassword(
      email: email,
      password: password,
      code: code,
    );
    isLoading.value = false;

    if (result.success) {
      Get.snackbar("Success", "Password reset successfully");
      Get.offAll(() => LoginScreen());
    } else {
      Get.snackbar("Error", result.message ?? "Failed to reset password");
    }
  }
}

class CreateNewPasswordView extends StatelessWidget {
  final String email;
  final String code;

  CreateNewPasswordView({super.key, required this.email, required this.code});

  final ForgetPasswordController controller = Get.put(
    ForgetPasswordController(),
    tag: 'CreateNewPassword',
  );

  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: GlassBackground(
        child: SafeArea(
          child: ListView(
            padding: EdgeInsets.symmetric(horizontal: 30.w),
            children: [
              SizedBox(height: 100.h),

              Text(
                'Create new password',
                style: GoogleFonts.inter(
                  color: Colors.white,
                  fontSize: 24.sp,
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
              ),

              SizedBox(height: 10.h),

              Text(
                'Your new password must be unique \nfrom those previously used.',
                style: GoogleFonts.inter(color: Colors.grey, fontSize: 14.sp),
                textAlign: TextAlign.center,
              ),

              SizedBox(height: 60.h),

              /// ---------------- PASSWORD ----------------
              Text(
                'Enter New Password',
                style: GoogleFonts.inter(color: Colors.white, fontSize: 16),
              ),
              SizedBox(height: 12.h),

              Obx(
                () => CustomInputWidget(
                  backgroundColor: Colors.transparent,
                  height: 44.h,
                  borderRadius: 12,
                  hintText: 'Fc12@#%122',
                  hintTextColor: AppColor.textHint.withOpacity(.50),
                  fontSize: 12.sp,
                  obscureText: controller.isPasswordHidden.value,
                  leading: false,
                  horizontal: 12.w,
                  vertical: 10.h,
                  glassEffect: true,
                  borderColor: AppColor.blueLiteColor,
                  borderWidth: 1.0,
                  textEditingController: passwordController,
                  suffixIcon: IconButton(
                    icon: Icon(
                      controller.isPasswordHidden.value
                          ? Icons.visibility_off
                          : Icons.visibility,
                      color: Colors.white30,
                    ),
                    onPressed: () {
                      controller.isPasswordHidden.toggle();
                    },
                  ),
                  onChanged: (value) {},
                ),
              ),

              SizedBox(height: 20.h),

              /// ---------------- CONFIRM PASSWORD ----------------
              Text(
                'Confirm Password',
                style: GoogleFonts.inter(color: Colors.white, fontSize: 16),
              ),
              SizedBox(height: 12.h),

              Obx(
                () => CustomInputWidget(
                  backgroundColor: Colors.transparent,
                  height: 44.h,
                  borderRadius: 12,
                  hintText: 'Fc12@#%122',
                  hintTextColor: AppColor.textHint.withOpacity(.50),
                  fontSize: 12.sp,
                  obscureText: controller.isConfirmPasswordHidden.value,
                  leading: false,
                  horizontal: 12.w,
                  vertical: 10.h,
                  glassEffect: true,
                  borderColor: AppColor.blueLiteColor,
                  borderWidth: 1.0,
                  textEditingController: confirmPasswordController,
                  suffixIcon: IconButton(
                    icon: Icon(
                      controller.isConfirmPasswordHidden.value
                          ? Icons.visibility_off
                          : Icons.visibility,
                      color: Colors.white30,
                    ),
                    onPressed: () {
                      controller.isConfirmPasswordHidden.toggle();
                    },
                  ),
                  onChanged: (value) {},
                ),
              ),

              SizedBox(height: 80.h),

              CustomButton(
                title: 'Continue',
                fontSize: 18.sp,
                fontWeight: FontWeight.w700,
                radius: 14.r,
                // height: 46.h,
                onPress: () async {
                  await controller.resetPassword(
                    email,
                    code,
                    passwordController.text,
                    confirmPasswordController.text,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
