import 'package:Z99/presentation/widgets/glass_background.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../theams/app_color.dart';
import '../../../widgets/custom_button.dart';
import '../../../controllers/account_activation_controller.dart';

class AccountActivationView extends StatelessWidget {
  final String email;
  const AccountActivationView({super.key, required this.email});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(AccountActivationController());

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: GlassBackground(
        child: SafeArea(
          child: Stack(
            children: [
              AnimatedPositioned(
                duration: const Duration(milliseconds: 200),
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
                      'Account Activation',
                      style: GoogleFonts.inter(
                        color: Colors.white,
                        fontSize: 24.sp,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.20,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 5.h),
                    Text(
                      "Enter the activation code sent to\n$email",
                      style: GoogleFonts.inter(
                        color: Colors.grey,
                        fontSize: 16,
                        fontWeight: FontWeight.w400,
                        letterSpacing: 0.70,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 35.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        6,
                        (index) => Padding(
                          padding: EdgeInsets.only(right: index < 5 ? 10.w : 0),
                          child: _buildOtpField(controller, index),
                        ),
                      ),
                    ),
                    SizedBox(height: 30.h),
                    Obx(
                      () => CustomButton(
                        title: controller.isLoading.value
                            ? 'Verifying...'
                            : 'Activate',
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w700,
                        radius: 14.r,
                        // height: 46.h,
                        onPress: () async {
                          if (controller.otpCode.length == 6) {
                            await controller.verifyCode(email);
                          }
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

  Widget _buildOtpField(AccountActivationController controller, int index) {
    return GetBuilder<AccountActivationController>(
      builder: (ctrl) {
        return Container(
          height: 48.h,
          width: 45.w,
          decoration: BoxDecoration(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(14.09.sp),
            border: Border.all(
              color: ctrl.focusNodes[index].hasFocus
                  ? AppColor.textHint
                  : Colors.white24,
              width: .35.sp,
            ),
          ),
          child: Center(
            child: TextField(
              controller: ctrl.controllers[index],
              focusNode: ctrl.focusNodes[index],
              textAlign: TextAlign.center,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(1),
              ],
              style: GoogleFonts.inter(
                color: Colors.white,
                fontSize: 28.sp,
                fontWeight: FontWeight.w600,
              ),
              decoration: const InputDecoration(
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
        );
      },
    );
  }
}
