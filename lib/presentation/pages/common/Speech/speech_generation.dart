import 'dart:ui';
import 'package:Z99/presentation/widgets/glass_background.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:get/get.dart';
import 'package:Z99/theams/app_color.dart';
import 'package:Z99/presentation/controllers/speech_generator_controller.dart';

class SpeechGeneratorScreen extends StatelessWidget {
  const SpeechGeneratorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(SpeechGeneratorController());

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1E1B4B), Color(0xFF0F0F1A)],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Get.back(),
                    ),
                    SizedBox(width: 12.w),
                    Text(
                      "Speech Generator",
                      style: GoogleFonts.inter(
                        fontSize: 24.sp,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 28.h),
                Text(
                  "Text:",
                  style: GoogleFonts.inter(
                    color: Colors.white70,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 8.h),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(16.r),
                    border: Border.all(color: Colors.white.withOpacity(0.15)),
                  ),
                  child: TextField(
                    controller: controller.textController,
                    maxLines: 5,
                    style: GoogleFonts.inter(
                      color: Colors.white,
                      fontSize: 15.sp,
                    ),
                    decoration: InputDecoration(
                      hintText: "Provide your speech...",
                      hintStyle: GoogleFonts.inter(color: Colors.white54),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.all(16.w),
                    ),
                    onChanged: (_) => controller.update(),
                  ),
                ),
                SizedBox(height: 28.h),
                Obx(
                  () => _buildDropdown(
                    "Voice ID",
                    controller.voice.value,
                    ["Voice.Woman", "Voice.Man", "Voice.Neutral"],
                    (val) => controller.voice.value = val!,
                  ),
                ),
                SizedBox(height: 24.h),
                Obx(
                  () => Column(
                    children: [
                      _buildSlider(
                        "Speed",
                        controller.speed.value,
                        0.5,
                        2.0,
                        (val) => controller.speed.value = val,
                      ),
                      _buildSlider(
                        "Volume",
                        controller.volume.value,
                        0.0,
                        1.0,
                        (val) => controller.volume.value = val,
                      ),
                      _buildSlider(
                        "Pitch",
                        controller.pitch.value,
                        0.5,
                        2.0,
                        (val) => controller.pitch.value = val,
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 16.h),
                Obx(
                  () => _buildDropdown(
                    "Emotion",
                    controller.emotion.value,
                    ["Happy", "Sad", "Angry", "Neutral"],
                    (val) => controller.emotion.value = val!,
                  ),
                ),
                SizedBox(height: 32.h),
                Row(
                  children: [
                    Obx(
                      () => Checkbox(
                        value: controller.englishNormalization.value,
                        activeColor: const Color(0xFF7C3AED),
                        onChanged: (val) =>
                            controller.englishNormalization.value = val!,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        "English normalization\nThis parameter supports English text normalization, which improves performance in number-reading scenarios.",
                        style: GoogleFonts.inter(
                          color: Colors.white70,
                          fontSize: 14.sp,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 32.h),
                Text(
                  "Advanced Options",
                  style: GoogleFonts.inter(
                    color: Colors.white70,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 12.h),
                Container(
                  padding: EdgeInsets.all(16.w),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.06),
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: Obx(
                    () => Column(
                      children: [
                        _buildDropdownField(
                          "Sample rate",
                          controller.sampleRate.value,
                          [
                            "Select the sample rate",
                            "44.1 kHz",
                            "48 kHz",
                            "96 kHz",
                          ],
                          (val) => controller.sampleRate.value = val,
                        ),
                        SizedBox(height: 16.h),
                        _buildDropdownField(
                          "Bitrate",
                          controller.bitrate.value,
                          [
                            "Select the bitrate",
                            "128 kbps",
                            "192 kbps",
                            "256 kbps",
                          ],
                          (val) => controller.bitrate.value = val,
                        ),
                        SizedBox(height: 16.h),
                        _buildDropdownField(
                          "Channel",
                          controller.channel.value,
                          ["Select the channel", "Mono", "Stereo"],
                          (val) => controller.channel.value = val,
                        ),
                        SizedBox(height: 16.h),
                        _buildDropdownField(
                          "Format",
                          controller.format.value,
                          ["Select format", "MP3", "WAV", "AAC"],
                          (val) => controller.format.value = val,
                        ),
                        SizedBox(height: 16.h),
                        _buildDropdownField(
                          "Language boost",
                          controller.languageBoost.value,
                          [
                            "Select the language",
                            "English",
                            "Spanish",
                            "French",
                          ],
                          (val) => controller.languageBoost.value = val,
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 40.h),
                Center(
                  child: GetBuilder<SpeechGeneratorController>(
                    builder: (ctrl) {
                      final isEnabled = ctrl.textController.text
                          .trim()
                          .isNotEmpty;
                      return GestureDetector(
                        onTap: isEnabled
                            ? () {
                                showDialog(
                                  context: context,
                                  barrierDismissible: false,
                                  builder: (dialogContext) {
                                    Future.delayed(
                                      const Duration(seconds: 4),
                                      () {
                                        Get.back(); // Close dialog
                                        Get.to(
                                          () => ResultScreen(
                                            generatedText:
                                                ctrl.textController.text,
                                          ),
                                        );
                                      },
                                    );
                                    return const ProcessingOverlay();
                                  },
                                );
                              }
                            : null,
                        child: Opacity(
                          opacity: isEnabled ? 1.0 : 0.5,
                          child: Container(
                            height: 60.h,
                            width: 340.w,
                            decoration: BoxDecoration(
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black12.withOpacity(.1),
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
                              borderRadius: BorderRadius.circular(52),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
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
                                      horizontal: 6.w,
                                      vertical: 6.h,
                                    ),
                                    decoration: BoxDecoration(
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black12.withOpacity(.1),
                                          blurRadius: 10,
                                          spreadRadius: 1,
                                          offset: const Offset(0, 4),
                                        ),
                                      ],
                                      color: AppColor.whiteColor.withOpacity(
                                        .1,
                                      ),
                                      borderRadius: BorderRadius.circular(52),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        SvgPicture.asset(
                                          "assets/image/sprk.svg",
                                        ),
                                        SizedBox(width: 5.w),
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
                    },
                  ),
                ),
                SizedBox(height: 60.h),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDropdown(
    String label,
    String value,
    List<String> items,
    ValueChanged<String?> onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(color: Colors.white70, fontSize: 14.sp),
        ),
        SizedBox(height: 8.h),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.08),
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: Colors.white.withOpacity(0.15)),
          ),
          child: DropdownButton<String>(
            value: value,
            isExpanded: true,
            underline: const SizedBox(),
            dropdownColor: const Color(0xFF1E1B4B),
            style: GoogleFonts.inter(color: Colors.white, fontSize: 15.sp),
            icon: const Icon(Icons.arrow_drop_down, color: Colors.white70),
            items: items
                .map((item) => DropdownMenuItem(value: item, child: Text(item)))
                .toList(),
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }

  Widget _buildDropdownField(
    String label,
    String? value,
    List<String> items,
    ValueChanged<String?> onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(color: Colors.white70, fontSize: 14.sp),
        ),
        SizedBox(height: 8.h),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.08),
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: DropdownButton<String?>(
            value: value,
            isExpanded: true,
            underline: const SizedBox(),
            dropdownColor: const Color(0xFF1E1B4B),
            style: GoogleFonts.inter(color: Colors.white, fontSize: 14.sp),
            icon: const Icon(Icons.arrow_drop_down, color: Colors.white70),
            hint: Text(
              "Select...",
              style: GoogleFonts.inter(color: Colors.white54),
            ),
            items: items
                .map((item) => DropdownMenuItem(value: item, child: Text(item)))
                .toList(),
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }

  Widget _buildSlider(
    String label,
    double value,
    double min,
    double max,
    ValueChanged<double> onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(color: Colors.white70, fontSize: 14.sp),
        ),
        SliderTheme(
          data: SliderThemeData(
            trackHeight: 4.h,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 12),
            activeTrackColor: const Color(0xFF7C3AED),
            inactiveTrackColor: Colors.white.withOpacity(0.2),
            thumbColor: const Color(0xFF7C3AED),
          ),
          child: Slider(value: value, min: min, max: max, onChanged: onChanged),
        ),
      ],
    );
  }
}

class ProcessingOverlay extends StatelessWidget {
  const ProcessingOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
          child: Container(color: Colors.black.withOpacity(0.3)),
        ),
        Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 60.w,
                height: 60.h,
                child: const CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 6,
                  backgroundColor: Colors.white10,
                ),
              ),
              SizedBox(height: 40.h),
            ],
          ),
        ),
      ],
    );
  }
}

class ResultScreen extends StatelessWidget {
  final String generatedText;
  const ResultScreen({super.key, required this.generatedText});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GlassBackground(
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Get.back(),
                    ),
                    SizedBox(width: 12.w),
                    Text(
                      "Result",
                      style: GoogleFonts.inter(
                        fontSize: 24.sp,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 40.h),
                Container(
                  padding: EdgeInsets.all(16.w),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF2A1B4D), Color(0xFF1A0F2A)],
                    ),
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: Column(
                    children: [
                      Container(
                        height: 80.h,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12.r),
                          child: Image.asset(
                            'assets/image/wave.png',
                            fit: BoxFit.contain,
                            width: double.infinity,
                            height: 80.h,
                          ),
                        ),
                      ),
                      SizedBox(height: 16.h),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 16.w,
                          vertical: 4.h,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(100.r),
                          color: Colors.white.withOpacity(0.1),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.play_arrow_rounded,
                              color: Colors.white,
                              size: 32.r,
                            ),
                            SizedBox(width: 6.w),
                            Text(
                              "0:05 / 0:05",
                              style: GoogleFonts.inter(
                                color: Colors.white70,
                                fontSize: 12.sp,
                              ),
                            ),
                            SizedBox(width: 8.w),
                            Expanded(
                              child: SliderTheme(
                                data: SliderThemeData(
                                  trackHeight: 6.h,
                                  thumbShape: const RoundSliderThumbShape(
                                    enabledThumbRadius: 0,
                                  ),
                                  activeTrackColor: const Color(0xFF7C3AED),
                                  inactiveTrackColor: Colors.white.withOpacity(
                                    0.2,
                                  ),
                                  overlayColor: Colors.transparent,
                                ),
                                child: Slider(value: 1.0, onChanged: (_) {}),
                              ),
                            ),
                            SizedBox(width: 12.w),
                            Icon(
                              Icons.volume_up,
                              color: Colors.white70,
                              size: 24.r,
                            ),
                            GestureDetector(
                              onTap: () {
                                Get.bottomSheet(
                                  const AudioOptionsBottomSheet(),
                                  backgroundColor: Colors.transparent,
                                  barrierColor: Colors.black.withOpacity(0.7),
                                  isScrollControlled: true,
                                );
                              },
                              child: Icon(
                                Icons.more_vert_outlined,
                                color: Colors.white70,
                                size: 24.r,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                SizedBox(height: 32.h),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class AudioOptionsBottomSheet extends StatelessWidget {
  const AudioOptionsBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.12),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 40.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40.w,
                  height: 4.h,
                  margin: EdgeInsets.only(bottom: 24.h),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade600,
                    borderRadius: BorderRadius.circular(2.r),
                  ),
                ),
              ),
              SizedBox(height: 24.h),
              _optionRow(context, "assets/icon/download.svg", "Download ", () {
                Get.snackbar("Download", "Downloading audio...");
                Get.back();
              }),
              SizedBox(height: 16.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget _optionRow(
    BuildContext context,
    String icon,
    String label,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        children: [
          SvgPicture.asset(icon),
          SizedBox(width: 16.w),
          Text(
            label,
            style: GoogleFonts.inter(color: Colors.white, fontSize: 20.sp),
          ),
        ],
      ),
    );
  }
}
