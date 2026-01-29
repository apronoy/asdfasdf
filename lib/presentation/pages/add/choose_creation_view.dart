// lib/views/choose_creation_view.dart  (or wherever your file is)
import 'package:Z99/presentation/widgets/glass_background.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart'; // ← ADD THIS IMPORT
import 'package:google_fonts/google_fonts.dart';

import '../../../theams/app_color.dart';
import '../../controllers/user_controller.dart';

class ChooseCreationView extends StatelessWidget {
  const ChooseCreationView({super.key});

  static const List<Map<String, String>> creationItems = [
    {
      "icon": "assets/image/tv.png",
      "title": "Text to video",
      "subtitle": "Create stunning videos from your prompts",
      "route": "/textToVideoModels",
      "model_type": "text_to_video",
    },
    {
      "icon": "assets/image/it.png",
      "title": "Image tools",
      "subtitle": "Tools for background removal, editing, and more",
      "route": "/imageTools",
      "model_type": "image_tool",
    },
    {
      "icon": "assets/image/ve.png",
      "title": "Video effects",
      "subtitle": "Add effects, remove watermarks, and more",
      "route": "/videoEffects",
      "model_type": "video_effect",
    },
    {
      "icon": "assets/image/se.png",
      "title": "Sound effects",
      "subtitle": "Add sound enhancements to your recordings",
      "route": "/soundEffects",
      "model_type": "text_to_speech",
    },
    {
      "icon": "assets/image/vu.png",
      "title": "Video upscaler",
      "subtitle": "Upgrade resolution. Sharpen every detail",
      "route": "/upscaler",
      "model_type": "video_upscaler",
    },
    {
      "icon": "assets/image/i3d.png",
      "title": "Image to 3D",
      "subtitle": "Transform your images into 3D models",
      "route": "/image to 3d models",
      "model_type": "image_to_3d",
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GlassBackground(
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                    SizedBox(width: 20.w),
                    Text(
                      'Tools',
                      style: GoogleFonts.inter(
                        fontSize: 22.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColor.whiteColor,
                      ),
                    ),
                    Spacer(),
                    // Credit Badge - Fixed overflow by removing fixed width
                    // Credit Badge
                    Container(
                      height: 36.h,
                      constraints: BoxConstraints(minWidth: 100.w),
                      padding: EdgeInsets.symmetric(horizontal: 12.w),
                      decoration: BoxDecoration(
                        color: AppColor.topCreditColor.withOpacity(.5),
                        borderRadius: BorderRadius.circular(14.r),
                      ),
                      child: Center(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SvgPicture.asset("assets/image/sprk.svg"),
                            SizedBox(width: 8.w),
                            Obx(() {
                              final userController = Get.find<UserController>();
                              return Text(
                                "Credit: ${userController.credits.value}",
                                style: GoogleFonts.inter(
                                  color: AppColor.whiteColor,
                                  fontSize: 14.sp,
                                ),
                              );
                            }),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 40.h),

                Text(
                  'Choose Way Of Creation',
                  style: GoogleFonts.inter(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColor.whiteColor,
                  ),
                ),
                //apni ayta use kore nicher text ta delete kore dien
                // InkWell(
                //   onTap: () {
                //     Get.to(SpeechGeneratorScreen());
                //   },
                //   child: Text(
                //     'Here is Speech Generate check it',
                //     style: GoogleFonts.inter(
                //       fontSize: 20.sp,
                //       fontWeight: FontWeight.w600,
                //       color: AppColor.redColor,
                //     ),
                //   ),
                // ),
                SizedBox(height: 24.h),
                Expanded(
                  child: Obx(() {
                    final userController = Get.find<UserController>();
                    final isSubscribed = userController.isSubscribed.value;
                    final hasCredits = userController.credits.value > 0;
                    final isUnlocked = isSubscribed || hasCredits;

                    return ListView.builder(
                      physics: const BouncingScrollPhysics(),
                      itemCount: creationItems.length,
                      itemBuilder: (context, index) {
                        final item = creationItems[index];
                        return Padding(
                          padding: EdgeInsets.only(bottom: 16.h),
                          child: _CreationItem(
                            iconPath: item["icon"]!,
                            title: item["title"]!,
                            subtitle: item["subtitle"]!,
                            routeName: item["route"]!,
                            modelType: item["model_type"]!,
                            isLocked: !isUnlocked,
                          ),
                        );
                      },
                    );
                  }),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ignore: unused_element
class _CreditBadge extends StatelessWidget {
  final String credits;

  const _CreditBadge({required this.credits});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 36.h,
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      decoration: BoxDecoration(
        color: AppColor.topCreditColor.withOpacity(0.5),
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: AppColor.topCreditColor.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SvgPicture.asset("assets/image/sprk.svg", height: 20.h),
          SizedBox(width: 8.w),
          Obx(() {
            final userController = Get.find<UserController>();
            return Text(
              "Credit: ${userController.credits.value.toString().padLeft(2, '0')}",
              style: GoogleFonts.inter(
                color: Colors.white,
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _CreationItem extends StatelessWidget {
  final String iconPath, title, subtitle, routeName, modelType;
  final bool isLocked;

  const _CreationItem({
    required this.iconPath,
    required this.title,
    required this.subtitle,
    required this.routeName,
    required this.modelType,
    this.isLocked = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(20.r),
        onTap: () {
          if (isLocked) {
            Get.snackbar(
              "Premium Feature",
              "Subscribe to unlock $title and start creating!",
              backgroundColor: AppColor.topCreditColor,
              colorText: Colors.white,
              snackPosition: SnackPosition.BOTTOM,
            );
          } else {
            Get.toNamed(
              '/ModelSelectionPage',
              arguments: {'model_type': modelType, 'title': title},
            );
          }
        },

        child: Container(
          height: 88.h,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20.r),
            color: const Color(0xFF121212),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.horizontal(
                  left: Radius.circular(20),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(10.0),
                  child: Container(
                    width: 80.w,
                    height: 80.h,
                    padding: EdgeInsets.all(16.w),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(16),
                        topRight: Radius.circular(16),
                        bottomRight: Radius.circular(16),
                      ),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color(0XFFB451C6).withOpacity(isLocked ? 0.5 : 1),
                          Color(0XFFB451C6).withOpacity(isLocked ? 0.5 : 1),

                          Color(0XFF8AB9CE).withOpacity(isLocked ? 0.5 : 1),
                          Color(0XFF8AB9CE).withOpacity(isLocked ? 0.5 : 1),

                          // blue
                        ],
                      ),
                    ),
                    child: Stack(
                      children: [
                        Image.asset(
                          iconPath,
                          fit: BoxFit.cover,
                          color: isLocked
                              ? Colors.white.withOpacity(0.5)
                              : null,
                          colorBlendMode: isLocked ? BlendMode.modulate : null,
                        ),
                        if (isLocked)
                          Center(
                            child: Icon(
                              Icons.lock,
                              color: Colors.white,
                              size: 24.sp,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(width: 16.w),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.inter(
                        fontSize: 15.sp,
                        color: isLocked ? Colors.white60 : Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.inter(
                        fontSize: 12.sp,
                        color: isLocked
                            ? Colors.grey.shade600
                            : Colors.grey.shade400,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.only(right: 16.w),
                child: Icon(
                  isLocked ? Icons.lock : Icons.chevron_right_rounded,
                  color: isLocked
                      ? Colors.amber.withOpacity(0.7)
                      : AppColor.whiteColor.withOpacity(0.7),
                  size: isLocked ? 24.sp : 28.sp,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
