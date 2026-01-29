import 'dart:ui';
import 'dart:io';
import 'package:Z99/presentation/pages/add/result_page.dart';
import 'package:Z99/presentation/widgets/glass_background.dart';
import 'package:Z99/theams/app_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:get/get.dart';
import 'package:Z99/presentation/controllers/prompt_input_controller.dart';

class PromptInputPage extends StatelessWidget {
  final String selectedModel;
  final String modelType;
  final String provider;
  final String modelId;
  final String? baseCost;

  const PromptInputPage({
    super.key,
    required this.selectedModel,
    required this.modelType,
    required this.provider,
    required this.modelId,
    this.baseCost,
  });

  @override
  Widget build(BuildContext context) {
    // Initialize controller with unique tag
    Get.put(
      PromptInputController(
        modelType: modelType,
        provider: provider,
        modelId: modelId,
        requiredCredits: int.tryParse(baseCost ?? "10") ?? 10,
      ),
      tag: '$modelType-$modelId',
    );

    bool needsImage = [
      "image_editor",
      "image_tool",
      "video_upscaler",
      "image_to_3d",
      "video_effect",
    ].contains(modelType);

    bool needsMessage = [
      "text_to_image",
      "image_editor",
      "image_tool",
      "text_to_video",
      "text_to_speech",
    ].contains(modelType);

    return GetX<PromptInputController>(
      tag: '$modelType-$modelId',
      builder: (controller) {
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
              modelType.replaceAll("_", " ").toUpperCase(),
              style: GoogleFonts.inter(
                fontSize: 18.sp,
                color: AppColor.whiteColor,
              ),
            ),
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
                        if (needsImage) ...[
                          Text(
                            "Upload Content",
                            style: GoogleFonts.inter(
                              color: Colors.white,
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(height: 12.h),
                          GestureDetector(
                            onTap: () => controller.pickFile(),
                            child: Container(
                              height: 120.h,
                              width: double.infinity,
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(16.r),
                                border: Border.all(
                                  color: Colors.white24,
                                  style: BorderStyle.solid,
                                ),
                              ),
                              child: controller.selectedFile.value == null
                                  ? Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.add_photo_alternate_outlined,
                                          color: Colors.white70,
                                          size: 32.sp,
                                        ),
                                        SizedBox(height: 8.h),
                                        const Text(
                                          "Select Image/Video",
                                          style: TextStyle(
                                            color: Colors.white60,
                                          ),
                                        ),
                                      ],
                                    )
                                  : ClipRRect(
                                      borderRadius: BorderRadius.circular(16.r),
                                      child: Image.file(
                                        File(
                                          controller.selectedFile.value!.path,
                                        ),
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                            ),
                          ),
                          SizedBox(height: 24.h),
                        ],
                        if (needsMessage) ...[
                          Row(
                            children: [
                              Text(
                                "Instructions",
                                style: GoogleFonts.inter(
                                  color: Colors.white,
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              if ([
                                "text_to_image",
                                "text_to_video",
                              ].contains(modelType))
                                Text(
                                  " *",
                                  style: TextStyle(
                                    color: Colors.redAccent,
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                            ],
                          ),
                          SizedBox(height: 12.h),
                          TextField(
                            controller: controller.controller,
                            maxLines: modelType == "text_to_speech" ? 10 : 4,
                            style: const TextStyle(color: Colors.white),
                            decoration: InputDecoration(
                              hintText: modelType == "text_to_speech"
                                  ? "Enter text to convert to speech..."
                                  : modelType == "text_to_image"
                                  ? "Describe the image you want to generate..."
                                  : modelType == "text_to_video"
                                  ? "Describe the video you want to create..."
                                  : "What would you like to do?",
                              hintStyle: TextStyle(
                                color: Colors.white24,
                                fontSize: 14.sp,
                              ),
                              filled: true,
                              fillColor: Colors.white.withOpacity(0.08),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16.r),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                          SizedBox(height: 24.h),
                        ],
                        _buildSpecificInputs(controller),
                        if (controller.errorMessage.value != null)
                          Padding(
                            padding: EdgeInsets.only(top: 20.h),
                            child: Container(
                              padding: EdgeInsets.all(12.r),
                              decoration: BoxDecoration(
                                color: Colors.redAccent.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12.r),
                                border: Border.all(
                                  color: Colors.redAccent.withOpacity(0.3),
                                ),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.error_outline,
                                    color: Colors.redAccent,
                                  ),
                                  SizedBox(width: 12.w),
                                  Expanded(
                                    child: Text(
                                      controller.errorMessage.value!,
                                      style: GoogleFonts.inter(
                                        color: Colors.redAccent,
                                        fontSize: 14.sp,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        SizedBox(height: 100.h),
                      ],
                    ),
                  ),
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: Padding(
                      padding: EdgeInsets.only(bottom: 24.h),
                      child: GestureDetector(
                        onTap: () =>
                            controller.generateTask(context, (params, session) {
                              Get.to(
                                () => ResultPage(
                                  prompt: controller.controller.text.isNotEmpty
                                      ? controller.controller.text
                                      : "Task",
                                  model: selectedModel,
                                  ratio: controller.selectedRatio.value,
                                  modelType: modelType,
                                  sessionId: session,
                                  initialParams: params,
                                ),
                              );
                            }),
                        child: Container(
                          height: 56.h,
                          width: 340.w,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [
                                Color(0xFFB451C6),
                                Color(0xFF8B61F2),
                                Color(0xFF8AB9CE),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(28.r),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.purple.withOpacity(0.3),
                                blurRadius: 15,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          child: Center(
                            child: Text(
                              "GENERATE",
                              style: GoogleFonts.inter(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (controller.isGenerating.value) _buildLoadingOverlay(),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSpecificInputs(PromptInputController controller) {
    switch (modelType) {
      case "text_to_image":
        // Wavespeed also supports these standard sizes usually, or flexible.
        // Prompt says: OpenAI: 1024, 1536 (with height 1024), Wavespeed: Any size.
        // We will offer standard presets for simplicity.
        List<String> sizeOptions = ["512", "768", "1024", "1536"];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDropdown(
              "Number of Images",
              controller.numImages.value.toString(),
              ["1"],
              (val) => controller.numImages.value = int.parse(val!),
            ),
            _buildDropdown(
              "Width",
              controller.imageWidth.value.toString(),
              sizeOptions,
              (val) => controller.imageWidth.value = int.parse(val!),
            ),
            _buildDropdown(
              "Height",
              controller.imageHeight.value.toString(),
              sizeOptions,
              (val) => controller.imageHeight.value = int.parse(val!),
            ),
          ],
        );
      case "text_to_video":
        if (provider.toLowerCase().contains("google")) {
          // Google Veo
          return Column(
            children: [
              _buildDropdown(
                "Aspect Ratio",
                controller.selectedRatio.value,
                ["16:9", "9:16", "1:1"],
                (val) => controller.selectedRatio.value = val!,
              ),
              _buildDropdown(
                "Resolution",
                controller.selectedResolution.value,
                ["480p", "720p", "1080p"],
                (val) => controller.selectedResolution.value = val!,
              ),
            ],
          );
        } else if (provider.toLowerCase().contains("openai") ||
            modelId.toLowerCase().contains("sora-2-pro")) {
          // OpenAI Sora
          // Duration: "4", "8", "12"
          // Resolution Constraints need width/height. We'll simplify with Dropdowns or preset resolutions.
          return Column(
            children: [
              _buildDropdown(
                "Duration (seconds)",
                controller.duration.value
                    .toInt()
                    .toString(), // store as int in controller but string in UI/Payload
                ["4", "8", "12"],
                (val) => controller.duration.value = double.parse(val!),
              ),
              _buildDropdown(
                "Size",
                "${controller.imageWidth.value}x${controller.imageHeight.value}",
                ["720x1280", "1280x720", "1024x1792", "1792x1024"],
                (val) {
                  final parts = val!.split('x');
                  controller.imageWidth.value = int.parse(parts[0]);
                  controller.imageHeight.value = int.parse(parts[1]);
                },
              ),
              // _buildDropdown(
              //   "Height",
              //   controller.imageHeight.value.toString(),
              //   ["720", "1280", "1792"],
              //   (val) => controller.imageHeight.value = int.parse(val!),
              // ),
            ],
          );
        } else if (provider.toLowerCase().contains("openai") ||
            modelId.toLowerCase().contains("sora-2")) {
          // OpenAI Sora
          // Duration: "4", "8", "12"
          // Resolution Constraints need width/height. We'll simplify with Dropdowns or preset resolutions.
          return Column(
            children: [
              _buildDropdown(
                "Duration (seconds)",
                controller.duration.value
                    .toInt()
                    .toString(), // store as int in controller but string in UI/Payload
                ["4", "8", "12"],
                (val) => controller.duration.value = double.parse(val!),
              ),
              _buildDropdown(
                "Size",
                "${controller.imageWidth.value}x${controller.imageHeight.value}",
                ["720x1280", "1280x720"],
                (val) {
                  final parts = val!.split('x');
                  controller.imageWidth.value = int.parse(parts[0]);
                  controller.imageHeight.value = int.parse(parts[1]);
                },
              ),
              // _buildDropdown(
              //   "Height",
              //   controller.imageHeight.value.toString(),
              //   ["720", "1280"],
              //   (val) => controller.imageHeight.value = int.parse(val!),
              // ),
            ],
          );
        } else {
          // Wavespeed AI
          return Column(
            children: [
              _buildSlider(
                "Duration (sec)",
                controller.duration.value < 5 ? 5 : controller.duration.value,
                5,
                10, // Wavespeed usually caps around 10 or 5? Prompt default 5.
                (val) => controller.duration.value = val,
              ),
              _buildDropdown(
                "Resolution",
                controller.selectedResolution.value == "4k"
                    ? "1080p"
                    : controller.selectedResolution.value,
                ["480p", "720p", "1080p"],
                (val) => controller.selectedResolution.value = val!,
              ),
              SwitchListTile(
                title: const Text(
                  "Generate Audio",
                  style: TextStyle(color: Colors.white),
                ),
                value: controller.generateAudio.value,
                onChanged: (val) => controller.generateAudio.value = val,
                activeColor: Colors.purpleAccent,
              ),
              _buildSlider(
                "Seed",
                controller.seed.value.toDouble(),
                -1,
                1000,
                (val) => controller.seed.value = val.toInt(),
              ),
            ],
          );
        }
      case "image_editor":
        return Column(
          children: [
            _buildDropdown(
              "Aspect Ratio",
              controller.selectedRatio.value,
              ["1:1", "16:9", "9:16", "4:3", "3:4"],
              (val) => controller.selectedRatio.value = val!,
            ),
            _buildDropdown(
              "Output Format",
              controller.selectedFormat.value,
              ["jpeg", "png", "webp"],
              (val) => controller.selectedFormat.value = val!,
            ),
          ],
        );
      case "image_tool":
        return Column(
          children: [
            _buildDropdown(
              "Style",
              controller.selectedStyle.value,
              ["default", "realistic", "anime", "artistic"],
              (val) => controller.selectedStyle.value = val!,
            ),
            _buildDropdown(
              "Target Language",
              controller.targetLanguage.value,
              ["english", "spanish", "french", "german", "chinese"],
              (val) => controller.targetLanguage.value = val!,
            ),
            _buildDropdown(
              "Target Resolution",
              controller.selectedResolution.value,
              ["1080p", "2k", "4k", "8k"],
              (val) => controller.selectedResolution.value = val!,
            ),
          ],
        );
      case "video_upscaler":
        return _buildDropdown(
          "Target Resolution",
          controller.selectedResolution.value,
          ["1080p", "2k", "4k", "8k"],
          (val) => controller.selectedResolution.value = val!,
        );
      case "video_effect":
        return Column(
          children: [
            _buildSlider(
              "Duration (sec)",
              controller.duration.value,
              1,
              10,
              (val) => controller.duration.value = val,
            ),
            // Assuming effects list should be comprehensive or fetched.
            // Using a small set for now as per prompt example "zoom"
            _buildDropdown(
              "Effect",
              controller.selectedEffect.value,
              ["zoom", "pan", "fade", "twist", "shake"],
              (val) => controller.selectedEffect.value = val!,
            ),
            _buildDropdown(
              "Resolution",
              controller.selectedResolution.value,
              ["480", "720", "1080"],
              (val) => controller.selectedResolution.value = val!,
            ),
            SwitchListTile(
              title: const Text(
                "Background Music",
                style: TextStyle(color: Colors.white),
              ),
              value: controller.bgm.value,
              onChanged: (val) => controller.bgm.value = val,
              activeColor: Colors.purpleAccent,
            ),
            SwitchListTile(
              title: const Text(
                "Sound Effects",
                style: TextStyle(color: Colors.white),
              ),
              value: controller.soundEffectSwitch.value,
              onChanged: (val) => controller.soundEffectSwitch.value = val,
              activeColor: Colors.purpleAccent,
            ),
            _buildDropdown(
              "Template",
              controller.template.value,
              ["sexy_devil", "angel", "cyberpunk", "none"],
              (val) => controller.template.value = val!,
            ),
            _buildSlider(
              "Seed",
              controller.seed.value.toDouble(),
              -1,
              1000,
              (val) => controller.seed.value = val.toInt(),
            ),
          ],
        );
      case "text_to_speech":
        return Column(
          children: [
            _buildSlider(
              "Speed",
              controller.speechSpeed.value,
              0.5,
              2.0,
              (val) => controller.speechSpeed.value = val,
            ),
            _buildSlider(
              "Pitch",
              controller.pitch.value,
              0.5,
              2.0,
              (val) => controller.pitch.value = val,
            ),
            _buildSlider(
              "Volume",
              controller.volume.value,
              0.0,
              1.0,
              (val) => controller.volume.value = val,
            ),
            _buildDropdown(
              "Voice",
              controller.voiceId.value,
              ["Wise_Woman", "Deep_Man", "Energetic_Kid"],
              (val) => controller.voiceId.value = val!,
            ),
            _buildDropdown(
              "Format",
              controller.selectedFormat.value,
              ["mp3", "wav", "ogg"],
              (val) => controller.selectedFormat.value = val!,
            ),
            _buildDropdown(
              "Emotion",
              controller.emotion.value,
              ["Neutral", "Happy", "Sad", "Angry"],
              (val) => controller.emotion.value = val!,
            ),
          ],
        );
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildDropdown(
    String label,
    String value,
    List<String> options,
    ValueChanged<String?> onChanged,
  ) {
    return Padding(
      padding: EdgeInsets.only(bottom: 16.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(color: Colors.white70, fontSize: 13.sp),
          ),
          SizedBox(height: 8.h),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: DropdownButton<String>(
              value: options.contains(value) ? value : options.first,
              isExpanded: true,
              dropdownColor: const Color(0xFF1A1A1A),
              underline: const SizedBox(),
              items: options
                  .map(
                    (String opt) => DropdownMenuItem(
                      value: opt,
                      child: Text(
                        opt,
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  )
                  .toList(),
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSlider(
    String label,
    double value,
    double min,
    double max,
    ValueChanged<double> onChanged,
  ) {
    return Padding(
      padding: EdgeInsets.only(bottom: 16.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: TextStyle(color: Colors.white70, fontSize: 13.sp),
              ),
              Text(
                value.toStringAsFixed(1),
                style: const TextStyle(color: Colors.white),
              ),
            ],
          ),
          Slider(
            value: value,
            min: min,
            max: max,
            onChanged: onChanged,
            activeColor: Colors.purpleAccent,
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingOverlay() {
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
      child: Container(
        color: Colors.black.withOpacity(0.5),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(color: Colors.white),
              SizedBox(height: 20.h),
              Text(
                "Processing Task...",
                style: GoogleFonts.inter(color: Colors.white, fontSize: 16.sp),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
