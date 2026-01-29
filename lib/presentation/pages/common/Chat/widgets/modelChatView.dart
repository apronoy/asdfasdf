import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_instance/src/extension_instance.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../../data/models/chat_message.dart';
import '../../../../controllers/model_chat_controller.dart';
import '../../../../widgets/glass_background.dart';
import '../../../../widgets/message_bubble.dart';

/// Dedicated chat screen - UPDATED with NEW UI (Avatars, Free/Plus, Bottom Bar)
class ModelChatView extends StatefulWidget {
  final String modelName;
  final int modelId;
  final int? sessionId;
  final String sessionType;

  const ModelChatView({
    super.key,
    required this.modelName,
    required this.modelId,
    this.sessionId,
    this.sessionType = "chat",
    String? baseCost,
  });

  @override
  State<ModelChatView> createState() => _ModelChatViewState();
}

class _ModelChatViewState extends State<ModelChatView> {
  late ModelChatController controller;

  @override
  void initState() {
    controller = Get.put(
      ModelChatController(
        modelName: widget.modelName,
        modelId: widget.modelId,
        initialSessionId: widget.sessionId,
        sessionType: widget.sessionType,
      ),
      tag:
          widget.sessionId?.toString() ??
          DateTime.now().millisecondsSinceEpoch.toString(),
    );
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    // final controller = Get.put(
    //   ModelChatController(
    //     modelName: modelName,
    //     modelId: modelId,
    //     initialSessionId: sessionId,
    //     sessionType: sessionType,
    //   ),
    //   tag:
    //   sessionId?.toString() ??
    //       DateTime.now().millisecondsSinceEpoch.toString(),
    // );

    return Scaffold(
      // resizeToAvoidBottomInset: false, // Fix double padding overflow
      body: GlassBackground(
        child: SafeArea(
          child: Stack(
            children: [
              Column(
                children: [
                  // NEW HEADER (Back button + Free/Plus Toggle + Edit Icon)
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 12.h,
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          icon: const Icon(
                            Icons.arrow_back,
                            color: Colors.white,
                          ),
                          onPressed: () => Get.back(),
                        ),
                        const Spacer(),
                        Obx(
                          () => Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 4.w,
                              vertical: 4.h,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              children: [
                                GestureDetector(
                                  onTap: () => controller.togglePlusMode(false),
                                  child: Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 12.w,
                                      vertical: 6.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color: !controller.isPlusMode.value
                                          ? Colors.white.withOpacity(0.15)
                                          : Colors.transparent,
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: Text(
                                      "Free",
                                      style: GoogleFonts.inter(
                                        color: !controller.isPlusMode.value
                                            ? Colors.white
                                            : Colors.white54,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13.sp,
                                      ),
                                    ),
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () => controller.togglePlusMode(true),
                                  child: Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 12.w,
                                      vertical: 6.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color: controller.isPlusMode.value
                                          ? Colors.white.withOpacity(0.15)
                                          : Colors.transparent,
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: Row(
                                      children: [
                                        SvgPicture.asset(
                                          "assets/image/sprk.svg",
                                          height: 14.h,
                                          color: Colors.amber,
                                        ),
                                        SizedBox(width: 4.w),
                                        Text(
                                          "Plus",
                                          style: GoogleFonts.inter(
                                            color: controller.isPlusMode.value
                                                ? Colors.white
                                                : Colors.white54,
                                            fontWeight: FontWeight.w600,
                                            fontSize: 13.sp,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const Spacer(),
                        IconButton(
                          icon: Icon(
                            Icons.edit_note_rounded,
                            color: Colors.white,
                            size: 28.r,
                          ),
                          onPressed: () => controller.startNewChat(),
                        ),
                      ],
                    ),
                  ),

                  Expanded(
                    child: Obx(() {
                      if (controller.isInitializing.value) {
                        return const Center(
                          child: CircularProgressIndicator(color: Colors.white),
                        );
                      }
                      if (controller.error.value != null) {
                        return Center(
                          child: Text(
                            controller.error.value!,
                            style: const TextStyle(color: Colors.redAccent),
                          ),
                        );
                      }
                      if (controller.messages.isEmpty) {
                        return _buildNewWelcomeState(controller); // PROMOTIONS
                      }
                      return ListView.builder(
                        controller: controller.scrollController,
                        padding: EdgeInsets.symmetric(
                          horizontal: 16.w,
                          vertical: 20.h,
                        ),
                        itemCount:
                            controller.messages.length +
                            (controller.isSending.value ? 1 : 0),
                        itemBuilder: (context, index) {
                          if (index == controller.messages.length) {
                            return MessageBubble(
                              message: ChatMessage(
                                id: 0,
                                sender: 'ai',
                                content: "Thinking...",
                                images: const [],
                                timestamp: DateTime.now(),
                              ),
                            );
                          }
                          return MessageBubble(
                            message: controller.messages[index],
                          );
                        },
                      );
                    }),
                  ),

                  // NEW INPUT BAR (with functionality)
                  _buildNewInputBar(context, controller),
                ],
              ),
              // Video generation overlay (kept same)
              Obx(() {
                if (controller.isGeneratingVideo.value) {
                  return Positioned.fill(
                    child: Container(
                      color: Colors.black.withOpacity(0.6),
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: MediaQuery.of(context).size.width * 0.9,
                              child: AspectRatio(
                                aspectRatio: 16 / 9,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.black,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: Colors.white24,
                                      width: 1,
                                    ),
                                  ),
                                  child: Center(
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const CircularProgressIndicator(
                                          color: Colors.white,
                                        ),
                                        SizedBox(height: 12.h),
                                        Text(
                                          'Generating video...',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 16.sp,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }
                return const SizedBox.shrink();
              }),
            ],
          ),
        ),
      ),
    );
  }

  // NEW Welcome State with Horizontal Cards
  Widget _buildNewWelcomeState(ModelChatController controller) {
    return Column(
      children: [
        const Spacer(),
        SizedBox(height: 32.h),
        Text(
          "Your AI assistant — constantly learning, always improving.",
          textAlign: TextAlign.center,
          style: GoogleFonts.inter(
            color: Colors.white,
            fontSize: 20.sp,
            fontWeight: FontWeight.w700,
            height: 1.3,
          ),
        ),
        const Spacer(),
        // Horizontal Suggestion Cards
        SizedBox(
          height: 60.h,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            children: [
              _buildQuickActionCard(
                "Design a database schema",
                "for an online merch store",
                onTap: () {
                  controller.msgController.text =
                      "Design a database schema for an online merch store";
                  controller
                      .msgController
                      .selection = TextSelection.fromPosition(
                    TextPosition(offset: controller.msgController.text.length),
                  );
                  controller.focusNode.requestFocus();
                },
              ),
              _buildQuickActionCard(
                "Explain airplane turbulence",
                "to someone afraid of flying",
                onTap: () {
                  controller.msgController.text =
                      "Explain airplane turbulence to someone afraid of flying";
                  controller
                      .msgController
                      .selection = TextSelection.fromPosition(
                    TextPosition(offset: controller.msgController.text.length),
                  );
                  controller.focusNode.requestFocus();
                },
              ),
              _buildQuickActionCard(
                "Write a python script",
                "to automate daily tasks",
                onTap: () {
                  controller.msgController.text =
                      "Write a python script to automate daily tasks";
                  controller
                      .msgController
                      .selection = TextSelection.fromPosition(
                    TextPosition(offset: controller.msgController.text.length),
                  );
                  controller.focusNode.requestFocus();
                },
              ),
            ],
          ),
        ),
        SizedBox(height: 16.h),
      ],
    );
  }

  Widget _buildQuickActionCard(
    String title,
    String subtitle, {
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.only(right: 12.w),
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.08),
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: Colors.white.withOpacity(0.1)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              title,
              style: GoogleFonts.inter(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 13.sp,
              ),
            ),
            SizedBox(height: 2.h),
            Text(
              subtitle,
              style: GoogleFonts.inter(color: Colors.white54, fontSize: 11.sp),
            ),
          ],
        ),
      ),
    );
  }

  // NEW Input Bar with Bottom Actions
  Widget _buildNewInputBar(
    BuildContext context,
    ModelChatController controller,
  ) {
    // final bottomPadding = MediaQuery.of(context).viewInsets.bottom;
    return Obx(
      () => Container(
        padding: EdgeInsets.fromLTRB(
          20.w,
          4.h,
          20.w,
          // 20.h + (bottomPadding > 0 ? bottomPadding : 0),
          20.h,
        ),
        child: Column(
          children: [
            // Functional Input Field stylized as Pill
            Obx(() {
              if (controller.isRecording.value ||
                  controller.recordingPath.value != null) {
                return _buildVoiceUI(controller);
              }

              return Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 16.w,
                  vertical: controller.selectedFile.value != null ? 8.h : 0,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF2C2C3E),
                  borderRadius: BorderRadius.circular(28.r),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (controller.selectedFile.value != null)
                      Padding(
                        padding: EdgeInsets.only(bottom: 8.h),
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 12.w,
                            vertical: 6.h,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(16.r),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.description,
                                color: Colors.white70,
                                size: 20.r,
                              ),
                              SizedBox(width: 8.w),
                              Flexible(
                                child: Text(
                                  controller.selectedFile.value!.name,
                                  style: GoogleFonts.inter(
                                    color: Colors.white,
                                    fontSize: 14.sp,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              SizedBox(width: 8.w),
                              GestureDetector(
                                onTap: controller.clearFile,
                                child: Icon(
                                  Icons.close,
                                  color: Colors.white70,
                                  size: 20.r,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    TextField(
                      focusNode: controller.focusNode,
                      controller: controller.msgController,
                      style: GoogleFonts.inter(color: Colors.white),
                      decoration: InputDecoration(
                        contentPadding: EdgeInsets.symmetric(
                          vertical: 16.h,
                          horizontal: 16.w,
                        ),
                        hintText: "Ask me!",
                        hintStyle: GoogleFonts.inter(
                          color: Colors.white54,
                          fontSize: 15.sp,
                        ),
                        border: InputBorder.none,
                        isDense: true,
                      ),
                      maxLines: null,
                      onSubmitted: (_) => controller.sendMessage(),
                    ),
                  ],
                ),
              );
            }),
            SizedBox(height: 16.h),
            // Bottom Icons
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    GestureDetector(
                      onTap: () => controller.pickFile(),
                      child: Icon(Icons.add, color: Colors.white, size: 28.r),
                    ),
                    SizedBox(width: 16.w),
                    GestureDetector(
                      onTap: () => controller.toggleSearch(),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 16.w,
                          vertical: 8.h,
                        ),
                        decoration: BoxDecoration(
                          color: controller.isSearchEnabled.value
                              ? Colors.white
                              : const Color(0xFF1E1E2C),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: controller.isSearchEnabled.value
                                ? Colors.transparent
                                : Colors.white24,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.language,
                              color: controller.isSearchEnabled.value
                                  ? Colors.black
                                  : Colors.white,
                              size: 16.r,
                            ),
                            SizedBox(width: 8.w),
                            Text(
                              "Search",
                              style: GoogleFonts.inter(
                                color: controller.isSearchEnabled.value
                                    ? Colors.black
                                    : Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 13.sp,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    GestureDetector(
                      onTap: () => controller.handleVoiceAction(),
                      child: Icon(
                        Icons.mic_none_rounded,
                        color: Colors.white,
                        size: 26.r,
                      ),
                    ),
                    SizedBox(width: 16.w),
                    GestureDetector(
                      onTap: () => controller.sendMessage(),
                      child: Container(
                        padding: EdgeInsets.all(8.r),
                        decoration: const BoxDecoration(
                          color: Colors.white24,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.arrow_upward_rounded,
                          color: Colors.white,
                          size: 20.r,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            // if (bottomPadding == 0) SizedBox(height: 10.h),
          ],
        ),
      ),
    );
  }

  Widget _buildVoiceUI(ModelChatController controller) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28.r),
        border: Border.all(color: Colors.black, width: 1.5),
      ),
      child: Row(
        children: [
          // Play/Stop Icon (Matches the black triangle in design)
          GestureDetector(
            onTap: () {
              if (controller.isRecording.value) {
                controller.stopRecording();
              } else {
                // If stopped, we could implement a play preview here
              }
            },
            child: Icon(
              controller.isRecording.value
                  ? Icons.stop_rounded
                  : Icons.play_arrow_rounded,
              color: Colors.black,
              size: 32.r,
            ),
          ),
          SizedBox(width: 8.w),
          // Waveform
          Expanded(
            child: controller.isRecording.value
                ? _buildRecordingWaveform()
                : _buildStaticWaveform(),
          ),
          SizedBox(width: 12.w),
          // Duration or Action Buttons
          if (controller.isRecording.value)
            Text(
              "${controller.recordingDuration.value}s",
              style: GoogleFonts.inter(
                color: Colors.black,
                fontWeight: FontWeight.w700,
                fontSize: 14.sp,
              ),
            )
          else
            Row(
              children: [
                GestureDetector(
                  onTap: () => controller.cancelRecording(),
                  child: Icon(
                    Icons.delete_outline,
                    color: Colors.grey[700],
                    size: 24.r,
                  ),
                ),
                SizedBox(width: 12.w),
                GestureDetector(
                  onTap: () => controller.sendVoiceMessage(),
                  child: Container(
                    padding: EdgeInsets.all(6.r),
                    decoration: const BoxDecoration(
                      color: Colors.black,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.arrow_upward_rounded,
                      color: Colors.white,
                      size: 18.r,
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildRecordingWaveform() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(20, (index) {
        return TweenAnimationBuilder<double>(
          tween: Tween(begin: 5.0, end: 15.0),
          duration: Duration(milliseconds: 200 + (index * 50)),
          builder: (context, value, child) {
            return Container(
              margin: EdgeInsets.symmetric(horizontal: 1.5.w),
              width: 3.w,
              height: (5 + (index % 5) * 4)
                  .h, // Still static-ish but we can make it pulse
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(2.r),
              ),
            );
          },
        );
      }),
    );
  }

  Widget _buildStaticWaveform() {
    return Image.asset(
      "assets/image/wave.png",
      height: 30.h,
      color: Colors.black,
      fit: BoxFit.fitWidth,
      errorBuilder: (context, error, stackTrace) {
        // Fallback to dots if image not found
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(25, (index) {
            final height = (index % 5 == 0)
                ? 20.h
                : (index % 3 == 0)
                ? 15.h
                : 10.h;
            return Container(
              margin: EdgeInsets.symmetric(horizontal: 1.5.w),
              width: 2.w,
              height: height,
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(2.r),
              ),
            );
          }),
        );
      },
    );
  }
}
