import 'package:Z99/theams/app_color.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../controllers/onboarding_controller.dart';

class OnboardingView extends StatelessWidget {
  OnboardingView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(OnboardingController());

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.black, Color(0xFF1C0F2E), Colors.black],
          ),
        ),
        child: Stack(
          children: [
            /// MAIN CONTENT
            Column(
              children: [
                Expanded(
                  child: PageView(
                    controller: controller.pageController,
                    onPageChanged: controller.onPageChanged,
                    children: [
                      OnboardPage(
                        title: "Switch Modes, Keep Flow",
                        description:
                            "Move between different AI models instantly while your conversation \n and context stay intact.",
                        image: "assets/image/on1.jpg",
                      ),
                      OnboardPage(
                        title: "Fast & Smart Generation",
                        description:
                            "Experience lightning-fast content creation powered by intelligent AI technology.",
                        image: "assets/image/on2.jpg",
                      ),
                    ],
                  ),
                ),

                /// DOT INDICATOR
                Obx(
                  () => Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      2,
                      (index) => AnimatedContainer(
                        duration: Duration(milliseconds: 300),
                        margin: EdgeInsets.symmetric(horizontal: 4.w),
                        height: 8.h,
                        width: controller.currentIndex.value == index
                            ? 24.w
                            : 8.w,
                        decoration: BoxDecoration(
                          color: controller.currentIndex.value == index
                              ? AppColor.textHint
                              : Colors.white,
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                      ),
                    ),
                  ),
                ),

                SizedBox(height: 24.h),

                /// CONTINUE BUTTON
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24.w),
                  child: GestureDetector(
                    onTap: controller.nextPage,
                    child: Container(
                      height: 52.h,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(40.r),
                        gradient: LinearGradient(
                          colors: [
                            Color(0XFFB451C6),
                            Color(0XFF8B61F2),
                            Color(0XFF8AB9CE),
                          ],
                        ),
                      ),
                      child: Center(
                        child: Obx(
                          () => Text(
                            controller.currentIndex.value == 1
                                ? "Get Started"
                                : "Continue",
                            style: GoogleFonts.inter(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                SizedBox(height: 40.h),
              ],
            ),

            /// FLOATING SKIP BUTTON
            Positioned(
              top: 50.h,
              right: 20.w,
              child: GestureDetector(
                onTap: controller.skip,
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 18.w,
                    vertical: 4.h,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(30.r),
                    gradient: LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [
                        Color(0XFFB451C6),
                        Color(0XFF8B61F2),
                        Color(0XFF8AB9CE),

                        // blue
                      ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.35),
                        blurRadius: 12,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Text(
                    "Skip",
                    style: GoogleFonts.inter(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// ------------------------------------------------------
/// ONBOARD PAGE
/// ------------------------------------------------------

class OnboardPage extends StatelessWidget {
  final String title;
  final String description;
  final String image;

  OnboardPage({
    super.key,
    required this.title,
    required this.description,
    required this.image,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        /// IMAGE WITH GRADIENT FADE
        Stack(
          children: [
            Image.asset(
              image,
              width: double.infinity,
              height: 560.h,
              fit: BoxFit.cover,
            ),
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                height: 180.h,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Colors.black],
                  ),
                ),
              ),
            ),
          ],
        ),

        SizedBox(height: 30.h),

        Text(
          title,
          textAlign: TextAlign.center,
          style: GoogleFonts.inter(
            fontSize: 24.sp,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),

        SizedBox(height: 12.h),

        Padding(
          padding: EdgeInsets.symmetric(horizontal: 30.w),
          child: Text(
            description,
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(fontSize: 18.sp, color: Colors.white),
          ),
        ),
      ],
    );
  }
}
