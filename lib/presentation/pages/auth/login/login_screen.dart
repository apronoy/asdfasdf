import 'dart:ui';
import 'package:Z99/presentation/pages/auth/otp/reset_password.dart';
import 'package:Z99/presentation/widgets/glass_background.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../theams/app_color.dart';
import '../../../controllers/auth/login_controller.dart';
import '../../../widgets/custom_button.dart';
import '../../../widgets/custom_input_widget.dart';

import '../sign_up/sign_up_screen.dart';

class LoginScreen extends StatelessWidget {
  LoginScreen({super.key});

  final LoginController controller = Get.put(LoginController());

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        resizeToAvoidBottomInset: true, // Add this for better keyboard handling
        body: GlassBackground(
          child: SafeArea(
            child: SingleChildScrollView(
              // Changed from ListView to SingleChildScrollView
              physics: const ClampingScrollPhysics(), // Smoother scrolling
              padding: EdgeInsets.symmetric(horizontal: 30.w),
              child: Column(
                children: [
                  SizedBox(height: 66.h),
                  Text(
                    'Log in',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Welcome back to Z99',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      color: Colors.grey,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 25),

                  /// Email
                  CustomInputWidget(
                    backgroundColor: Colors.transparent,
                    height: 44.h,
                    borderRadius: 12,
                    keyboardType: TextInputType.emailAddress,
                    hintText: 'Email Address',
                    hintTextColor: Colors.white30,
                    fontSize: 12.sp,
                    textEditingController: controller.emailController,
                    leading: false,
                    horizontal: 12.w,
                    vertical: 10.h,
                    //glassEffect: true,
                    borderColor: AppColor.blueLiteColor,
                    borderWidth: 1.0,
                    onChanged: (_) {},
                  ),

                  const SizedBox(height: 18),

                  /// Password
                  CustomInputWidget(
                    backgroundColor: Colors.transparent,
                    keyboardType: TextInputType.visiblePassword,
                    height: 44.h,
                    borderRadius: 12,
                    hintText: 'Password',
                    hintTextColor: Colors.white30,
                    fontSize: 12.sp,
                    textEditingController: controller.passwordController,
                    obscureText: true,
                    leading: false,
                    horizontal: 12.w,
                    vertical: 10.h,
                    glassEffect: true,
                    borderWidth: 1.0,
                    borderColor: AppColor.blueLiteColor,
                    onChanged: (_) {},
                  ),

                  const SizedBox(height: 16),

                  Align(
                    alignment: Alignment.centerLeft,
                    child: GestureDetector(
                      onTap: () => Get.to(() => ResetPasswordView()),
                      child: Text(
                        'Forget Password?',
                        style: GoogleFonts.inter(
                          color: Colors.white54,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 30),

                  CustomButton(
                    title: 'Login',
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    // height: 46,
                    onPress: () async => controller.login(),
                  ),

                  const SizedBox(height: 24),

                  // OR SECTION
                  Center(
                    child: Row(
                      children: [
                        Expanded(
                          child: Divider(
                            color: AppColor.whiteLiteColor,
                            thickness: .1,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                          ),
                          child: Text(
                            'or continue with',
                            style: GoogleFonts.inter(
                              color: Colors.grey.withValues(alpha: .31),
                            ),
                          ),
                        ),
                        Expanded(
                          child: Divider(
                            color: AppColor.whiteLiteColor,
                            thickness: .1,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  _authButton(
                    icon: 'assets/image/apple.svg',
                    text: 'Continue with Apple',
                    onTap: () {},
                  ),

                  const SizedBox(height: 12),

                  _authButton(
                    icon: 'assets/image/google.svg',
                    text: 'Continue with Google',
                    onTap: () => controller.googleLoginFirebase(),
                  ),

                  const SizedBox(height: 20),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "Don't have an account?",
                        style: GoogleFonts.inter(color: Colors.white60),
                      ),
                      const SizedBox(width: 6),
                      GestureDetector(
                        onTap: () => Get.to(() => SignUpView()),
                        child: Text(
                          'Sign Up',
                          style: GoogleFonts.inter(
                            color: AppColor.textHint,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 20.h), // Bottom padding
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _authButton({
    required String text,
    String? icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            height: 52,
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColor.whiteLiteColor.withValues(alpha: 0.02),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: AppColor.whiteLiteColor.withValues(alpha: 0.15),
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  SvgPicture.asset(icon, height: 20, width: 20),
                  const SizedBox(width: 12),
                ],
                Text(
                  text,
                  style: GoogleFonts.inter(
                    color: AppColor.whiteColor,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}