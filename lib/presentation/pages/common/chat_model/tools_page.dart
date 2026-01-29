import 'package:Z99/presentation/controllers/gpts_tools_controller.dart';
import 'package:Z99/presentation/widgets/glass_background.dart';
import 'package:Z99/theams/app_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:get/get.dart';
import '../../../../presentation/controllers/user_controller.dart';

class GptsToolsScreen extends StatelessWidget {
  const GptsToolsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(GptsToolsController());

    return Scaffold(
      body: GlassBackground(
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Get.back(),
                    ),
                    SizedBox(width: 8.w),
                    Text(
                      "Z99 Tools",
                      style: GoogleFonts.inter(
                        fontSize: 22.sp,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                child: TextField(
                  controller: controller.searchController,
                  style: GoogleFonts.inter(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: "Search Z99...",
                    hintStyle: GoogleFonts.inter(color: Colors.white54),
                    prefixIcon: const Icon(Icons.search, color: Colors.white70),
                    filled: true,
                    fillColor: AppColor.textHint.withOpacity(0.215),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16.r),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: EdgeInsets.symmetric(vertical: 12.h),
                  ),
                ),
              ),
              SizedBox(
                height: 44.h,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  itemCount: controller.categories.length,
                  itemBuilder: (context, index) {
                    final category = controller.categories[index];

                    return Padding(
                      padding: EdgeInsets.only(right: 12.w),
                      child: Obx(() {
                        final isSelected = category == controller.selectedCategory.value;

                        return ChoiceChip(
                          label: Text(
                            category,
                            style: GoogleFonts.inter(
                              color: isSelected ? Colors.white : Colors.white70,
                              fontSize: 13.sp,
                              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                            ),
                          ),
                          selected: isSelected,
                          showCheckmark: false,
                          selectedColor: AppColor.textHint,
                          backgroundColor: AppColor.textHint2Color.withOpacity(0.92),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20.r),
                            side: BorderSide.none,
                          ),
                          onSelected: (selected) {
                            if (selected) {
                              controller.selectedCategory.value = category;
                            }
                          },
                        );
                      }),
                    );
                  },
                ),
              ),
              SizedBox(height: 16.h),
              Expanded(
                child: ListView.builder(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  itemCount: controller.tools.length,
                  itemBuilder: (context, index) {
                    final tool = controller.tools[index];
                    return _buildToolCard(tool);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildToolCard(Map<String, dynamic> tool) {
    final userController = Get.find<UserController>();

    return Obx(() {
      final isSubscribed = userController.isSubscribed.value;
      return GestureDetector(
        onTap: () {
          if (!isSubscribed) {
            Get.snackbar(
              "Upgrade Required",
              "Subscribe to unlock ${tool['title']} and more premium features!",
              backgroundColor: AppColor.topCreditColor,
              colorText: Colors.white,
              snackPosition: SnackPosition.BOTTOM,
            );
            return;
          }
        },
        child: Container(
          margin: EdgeInsets.only(bottom: 16.h),
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            color: AppColor.textHint.withOpacity(0.28),
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(
              color: isSubscribed
                  ? Colors.white.withOpacity(0.1)
                  : Colors.amber.withOpacity(0.3),
              width: isSubscribed ? 1 : 1.5,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Stack(
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(
                          vertical: 12.h,
                          horizontal: 16.w,
                        ),
                        decoration: BoxDecoration(
                          color: (tool['color'] as Color).withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: SvgPicture.asset(
                          tool['icon'] as String,
                          color: isSubscribed ? Colors.white : Colors.white38,
                        ),
                      ),
                      if (!isSubscribed)
                        Positioned(
                          right: -2,
                          top: -2,
                          child: Icon(
                            Icons.lock,
                            color: Colors.amber,
                            size: 14.sp,
                          ),
                        ),
                    ],
                  ),
                  SizedBox(width: 16.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tool['title'],
                          style: GoogleFonts.inter(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w700,
                            color: isSubscribed ? Colors.white : Colors.white54,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          tool['description'],
                          style: GoogleFonts.inter(
                            fontSize: 13.sp,
                            color: isSubscribed
                                ? Colors.white70
                                : Colors.white38,
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16.h),
              Align(
                alignment: Alignment.center,
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 20.w,
                    vertical: 10.h,
                  ),
                  decoration: BoxDecoration(
                    gradient: isSubscribed
                        ? const LinearGradient(
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                            colors: [
                              Color(0XFFB451C6),
                              Color(0XFF8B61F2),
                              Color(0XFF8AB9CE),
                            ],
                          )
                        : LinearGradient(
                            colors: [
                              Colors.grey.withOpacity(0.5),
                              Colors.grey.withOpacity(0.3),
                            ],
                          ),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Text(
                    isSubscribed ? "Up Coming" : "Unlock with Pro",
                    style: GoogleFonts.inter(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}
