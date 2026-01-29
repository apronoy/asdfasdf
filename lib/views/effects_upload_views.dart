import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../presentation/controllers/home_controller.dart';
import '../presentation/widgets/glass_button.dart';
import '../theams/app_color.dart';

class EffectsUploadView extends StatelessWidget {
  const EffectsUploadView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(HomeController());

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColor.textHint, AppColor.hintTextColor],
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: const BackButton(color: Colors.white),
          title: Text(
            "Effects",
            style: TextStyle(color: Colors.white, fontSize: 20.sp),
          ),
        ),
        body: Padding(
          padding: EdgeInsets.all(20.w),
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: Container(
                    width: 300.w,
                    height: 400.h,
                    decoration: BoxDecoration(
                      color: AppColor.greyColor,
                      borderRadius: BorderRadius.circular(24.r),
                      border: Border.all(color: AppColor.greyColor),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.image, size: 60, color: Colors.white54),
                        SizedBox(height: 20.h),
                        Text(
                          "Upload an Image",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18.sp,
                          ),
                        ),
                        Text(
                          "Best with a Portrait of a Person",
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 14.sp,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(height: 30.h),
              GlassButton(
                text: "20 Coin",
                onTap: () => controller.generateEffect(),
                loading: controller.isGenerating.value,
              ),
              SizedBox(height: 40.h),
            ],
          ),
        ),
      ),
    );
  }
}
