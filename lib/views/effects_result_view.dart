import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../presentation/controllers/home_controller.dart';
import '../presentation/widgets/glass_button.dart';
import '../theams/app_color.dart';

class EffectsResultView extends StatelessWidget {
  const EffectsResultView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<HomeController>();

    return Container(
      decoration: BoxDecoration(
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
                  child: Obx(
                    () => ClipRRect(
                      borderRadius: BorderRadius.circular(24.r),
                      child: Image.network(
                        controller.selectedImageUrl.value.isEmpty
                            ? "https://via.placeholder.com/600x800/B451C6/FFFFFF?text=Generated+Image"
                            : controller.selectedImageUrl.value,
                        fit: BoxFit.cover,
                        width: 300.w,
                        height: 500.h,
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 30.h),
              GlassButton(
                text: "Generate",
                onTap: () {
                  Get.back();
                  Get.back(); // back to home
                },
              ),
              SizedBox(height: 40.h),
            ],
          ),
        ),
      ),
    );
  }
}
