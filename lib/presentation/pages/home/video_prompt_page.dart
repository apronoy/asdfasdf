import 'dart:ui';
import 'package:Z99/presentation/pages/add/result_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:get/get.dart';
import 'package:Z99/presentation/widgets/glass_background.dart';
import 'package:Z99/theams/app_color.dart';
import '../../controllers/video_effect_controller.dart';

class VideoEffectPromptPage extends StatelessWidget {
  final String effectTitle;
  const VideoEffectPromptPage({super.key, required this.effectTitle});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(VideoEffectController());

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Get.back(),
        ),
        title: Text(
          effectTitle,
          style: GoogleFonts.inter(
            color: Colors.white,
            fontSize: 24.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: GlassBackground(
        child: SafeArea(
          child: Stack(
            children: [
              SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 20.h),
                    SizedBox(height: 16.h),
                    GestureDetector(
                      onTap: () => controller.pickImage(),
                      child: Container(
                        height: 180.h,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16.r),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.2),
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16.r),
                          child: Obx(
                            () => Stack(
                              fit: StackFit.expand,
                              children: [
                                if (controller.selectedImage.value != null)
                                  Image.file(
                                    controller.selectedImage.value!,
                                    fit: BoxFit.cover,
                                  ),
                                if (controller.selectedImage.value == null)
                                  Container(
                                    color: Colors.white.withOpacity(0.08),
                                    child: Center(
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          SvgPicture.asset(
                                            "assets/image/upload.svg",
                                          ),
                                          SizedBox(height: 12.h),
                                          Text(
                                            "Upload an image",
                                            style: GoogleFonts.inter(
                                              color: Colors.white.withOpacity(
                                                0.7,
                                              ),
                                              fontSize: 14.sp,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                          SizedBox(height: 6.h),
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Icon(
                                                Icons.info_outline,
                                                size: 10.sp,
                                                color: AppColor.textHint,
                                              ),
                                              SizedBox(width: 6.w),
                                              Text(
                                                "Best with a Portrait of a Person",
                                                style: GoogleFonts.inter(
                                                  color: AppColor.textHint,
                                                  fontSize: 11.sp,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                if (controller.selectedImage.value == null)
                                  Container(
                                    color: Colors.black.withOpacity(0.15),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 24.h),
                    Text(
                      "Negative prompt",
                      style: GoogleFonts.inter(
                        color: Colors.white,
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Stack(
                      children: [
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 16.w,
                            vertical: 16.h,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: TextField(
                            controller: controller.negativePromptController,
                            maxLines: 4,
                            maxLength: 300,
                            style: GoogleFonts.inter(
                              color: Colors.white,
                              fontSize: 14.sp,
                            ),
                            decoration: InputDecoration(
                              hintText: "Write a prompt... (optional)",
                              hintStyle: GoogleFonts.inter(
                                color: Colors.white.withOpacity(0.5),
                                fontSize: 14.sp,
                              ),
                              border: InputBorder.none,
                              counterText: "",
                            ),
                            onChanged: (_) => controller.update(),
                          ),
                        ),
                        Positioned(
                          right: 16.w,
                          bottom: 12.h,
                          child: GetBuilder<VideoEffectController>(
                            builder: (ctrl) {
                              return Text(
                                "${ctrl.negativePromptController.text.length}/300",
                                style: GoogleFonts.inter(
                                  color: AppColor.whiteColor.withOpacity(0.5),
                                  fontSize: 13.sp,
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 24.h),
                    Row(
                      children: [
                        Expanded(
                          child: Obx(
                            () => _DropdownField(
                              label: "Resolution",
                              value: controller.selectedResolution.value,
                              items: const ['360p', '540p', '720p', '1080p'],
                              onChanged: (v) =>
                                  controller.selectedResolution.value = v!,
                            ),
                          ),
                        ),
                        SizedBox(width: 16.w),
                        Expanded(
                          child: Obx(
                            () => _DropdownField(
                              label: "Duration",
                              value: controller.selectedDuration.value,
                              items: const ['3s', '5s', '8s', '10s'],
                              onChanged: (v) =>
                                  controller.selectedDuration.value = v!,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 24.h),
                    Obx(
                      () => _DropdownField(
                        label: "Effect Template",
                        value: controller.selectedEffect.value,
                        items: controller.availableEffects,
                        onChanged: (v) => controller.selectedEffect.value = v!,
                      ),
                    ),
                    SizedBox(height: 40.h),
                    Center(
                      child: Obx(() {
                        final isEnabled =
                            controller.selectedImage.value != null &&
                            !controller.isGenerating.value;
                        return GestureDetector(
                          onTap: isEnabled
                              ? () => controller.startGeneration(
                                  (sessionId) => Get.to(
                                    () => ResultPage(
                                      sessionId: sessionId,
                                      modelType: "video_effect",
                                      prompt: "Video Effect Generation",
                                      model: controller.modelId.toString(),
                                      ratio:
                                          controller.selectedResolution.value,
                                    ),
                                  ),
                                )
                              : null,
                          child: Opacity(
                            opacity: isEnabled ? 1.0 : 0.5,
                            child: Container(
                              height: 60.h,
                              width: double.infinity,
                              constraints: BoxConstraints(maxWidth: 340.w),
                              decoration: BoxDecoration(
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black12.withOpacity(0.1),
                                    blurRadius: 10,
                                    spreadRadius: 1,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                                gradient: const LinearGradient(
                                  begin: Alignment.centerLeft,
                                  end: Alignment.centerRight,
                                  colors: [
                                    Color(0xFFB451C6),
                                    Color(0xFF8B61F2),
                                    Color(0xFF8AB9CE),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(52.r),
                              ),
                              child: Padding(
                                padding: EdgeInsets.all(8.w),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Spacer(),
                                    Text(
                                      "Generate",
                                      style: GoogleFonts.inter(
                                        fontSize: 14.sp,
                                        fontWeight: FontWeight.bold,
                                        color: AppColor.whiteColor,
                                      ),
                                    ),
                                    SizedBox(width: 45.w),
                                    Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 12.w,
                                        vertical: 8.h,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColor.whiteColor.withOpacity(
                                          0.1,
                                        ),
                                        borderRadius: BorderRadius.circular(
                                          52.r,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black12.withOpacity(
                                              0.1,
                                            ),
                                            blurRadius: 10,
                                            spreadRadius: 1,
                                            offset: const Offset(0, 4),
                                          ),
                                        ],
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          SvgPicture.asset(
                                            "assets/image/sprk.svg",
                                          ),
                                          SizedBox(width: 6.w),
                                          Text(
                                            "20 Coin",
                                            style: GoogleFonts.inter(
                                              color: Colors.white,
                                              fontSize: 12.sp,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                    SizedBox(height: 40.h),
                  ],
                ),
              ),
              Obx(
                () => controller.isGenerating.value
                    ? BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                        child: Container(
                          color: Colors.black.withOpacity(0.4),
                          child: Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 4,
                                ),
                                SizedBox(height: 20.h),
                                Text(
                                  "Generating video...",
                                  style: GoogleFonts.inter(
                                    color: Colors.white,
                                    fontSize: 18.sp,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DropdownField extends StatelessWidget {
  final String label;
  final String value;
  final List<String> items;
  final ValueChanged<String?> onChanged;

  const _DropdownField({
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(
            color: Colors.white.withOpacity(0.7),
            fontSize: 12.sp,
          ),
        ),
        SizedBox(height: 8.h),
        Container(
          height: 48.h,
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: DropdownButton<String>(
            value: value,
            isExpanded: true,
            underline: const SizedBox(),
            icon: const Icon(Icons.keyboard_arrow_down, color: Colors.white),
            dropdownColor: const Color(0xFF1C2C4D),
            style: GoogleFonts.inter(color: Colors.white, fontSize: 14.sp),
            items: items
                .map((item) => DropdownMenuItem(value: item, child: Text(item)))
                .toList(),
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}
