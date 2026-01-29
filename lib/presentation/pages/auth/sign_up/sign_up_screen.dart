import 'dart:ui';

import 'package:Z99/presentation/widgets/glass_background.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../theams/app_color.dart';
import '../../../controllers/auth/signup_controller.dart';
import '../../../widgets/custom_button.dart';
import '../../../widgets/custom_input_widget.dart';
import '../login/login_screen.dart';

// Controller for UI state only

class SignUpView extends StatelessWidget {
  SignUpView({super.key});

  final SignUpController controller = Get.put(SignUpController());

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: GlassBackground(
          child: SafeArea(
            child: ListView(
              padding: EdgeInsets.symmetric(horizontal: 30.w),
              children: [
                SizedBox(height: 20.h),
                Text(
                  'Sign up',
                  style: GoogleFonts.inter(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.20,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 5.h),
                Text(
                  'Create an account to get started ',
                  style: GoogleFonts.inter(
                    color: Colors.grey,
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                    letterSpacing: 0.70,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 20.h),
                Align(
                  alignment: AlignmentGeometry.centerLeft,
                  child: Text(
                    'Name',
                    style: GoogleFonts.inter(
                      color: Colors.white,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w400,
                    ),
                    textAlign: TextAlign.left,
                  ),
                ),
                SizedBox(height: 10.h),
                CustomInputWidget(
                  backgroundColor: Colors.transparent,
                  height: 44.h,
                  borderRadius: 12,
                  hintText: 'Your name',
                  hintTextColor: Colors.white30,
                  fontSize: 12.sp,
                  leading: false,
                  horizontal: 12.w,
                  vertical: 10.h,
                  glassEffect: true,
                  borderWidth: 1.0,
                  borderColor: AppColor.blueLiteColor,
                  textEditingController: controller.nameController,
                  onChanged: (String value) {},
                ),
                SizedBox(height: 10.h),
                Align(
                  alignment: AlignmentGeometry.centerLeft,
                  child: Text(
                    'Email Address',
                    style: GoogleFonts.inter(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                    ),
                    textAlign: TextAlign.left,
                  ),
                ),
                SizedBox(height: 10.h),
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
                  borderWidth: 1.0,
                  borderColor: AppColor.blueLiteColor,
                  textEditingController: controller.emailController,
                  onChanged: (String value) {},
                ),
                SizedBox(height: 10.h),
                Align(
                  alignment: AlignmentGeometry.centerLeft,
                  child: Text(
                    'Password',
                    style: GoogleFonts.inter(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                    ),
                    textAlign: TextAlign.left,
                  ),
                ),
                SizedBox(height: 10.h),
                CustomInputWidget(
                  backgroundColor: Colors.transparent,
                  height: 44.h,
                  borderRadius: 12,
                  hintText: 'Create a Password',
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
                  onChanged: (String value) {},
                ),
                SizedBox(height: 10.h),
                Align(
                  alignment: AlignmentGeometry.centerLeft,
                  child: Text(
                    'Confirmed Password',
                    style: GoogleFonts.inter(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                    ),
                    textAlign: TextAlign.left,
                  ),
                ),
                SizedBox(height: 10.h),
                CustomInputWidget(
                  backgroundColor: Colors.transparent,
                  height: 44.h,
                  borderRadius: 12,
                  hintText: 'Enter Confirmed Password',
                  hintTextColor: Colors.white30,
                  fontSize: 12.sp,
                  textEditingController: controller.confirmedpasswordController,
                  obscureText: true,
                  leading: false,
                  horizontal: 12.w,
                  vertical: 10.h,
                  glassEffect: true,
                  borderWidth: 1.0,
                  borderColor: AppColor.blueLiteColor,
                  onChanged: (String value) {},
                ),
                SizedBox(height: 20.h),

                Padding(
                  padding: EdgeInsets.only(right: 15.w),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () {
                          controller.isRemembered.toggle();
                        },
                        child: Obx(
                          () => Container(
                            width: 24.w,
                            height: 24.h,
                            decoration: BoxDecoration(
                              color: Colors.transparent,
                              borderRadius: BorderRadius.circular(6.sp),
                              border: Border.all(
                                color: controller.isRemembered.value
                                    ? AppColor.blueLiteColor
                                    : AppColor.blueColor,
                              ),
                            ),
                            child: Center(
                              child: Icon(
                                Icons.check,
                                color: controller.isRemembered.value
                                    ? AppColor.textHint
                                    : Colors.transparent,
                                size: 20,
                              ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 10.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            RichText(
                              text: TextSpan(
                                style: GoogleFonts.inter(
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w400,
                                  color: AppColor.whiteLiteColor,
                                ),
                                children: [
                                  TextSpan(
                                    text: "I've read and agree with the ",
                                  ),
                                  TextSpan(
                                    text: "Terms and Conditions",
                                    style: GoogleFonts.inter(
                                      fontSize: 12,
                                      color: AppColor.textHint,
                                      fontWeight: FontWeight.w400,
                                    ),
                                    recognizer: TapGestureRecognizer()
                                      ..onTap = () {},
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: 2),
                            RichText(
                              text: TextSpan(
                                style: GoogleFonts.inter(
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w600,
                                  color: AppColor.whiteLiteColor,
                                ),
                                children: [
                                  const TextSpan(text: "and the "),
                                  TextSpan(
                                    text: "Privacy Policy",
                                    style: GoogleFonts.inter(
                                      color: AppColor.textHint,
                                      fontWeight: FontWeight.w400,
                                    ),
                                    recognizer: TapGestureRecognizer()
                                      ..onTap = () {},
                                  ),
                                  const TextSpan(text: "."),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 20.h),
                CustomButton(
                  title: 'Sign Up',
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w700,
                  radius: 14.r,
                  // height: 46.h,
                  onPress: () async => controller.register(),
                ),
                SizedBox(height: 20.h),
                SizedBox(height: 10.h),

                _authButton(
                  icon: 'assets/image/apple.svg',
                  text: 'Continue with Apple',
                  onTap: () {},
                ),

                SizedBox(height: 12.h),

                _authButton(
                  icon: 'assets/image/google.svg',
                  text: 'Continue with Google',
                  onTap: () {},
                ),

                SizedBox(height: 12.h),

                _authButton(
                  icon: null,
                  text: 'Continue with Email',
                  onTap: () {},
                ),

                SizedBox(height: 20.h),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Already have an account?",
                      style: GoogleFonts.inter(color: AppColor.whiteLiteColor),
                    ),
                    SizedBox(width: 6),
                    GestureDetector(
                      onTap: () => Get.to(() => LoginScreen()),
                      child: Text(
                        'Sign In',
                        style: GoogleFonts.inter(
                          color: AppColor.textHint,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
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
