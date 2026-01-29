import 'dart:ui';
import 'package:Z99/presentation/widgets/glass_background.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:Z99/core/services/download_service.dart';
import 'package:video_player/video_player.dart';
import 'package:Z99/presentation/controllers/user_controller.dart';
import 'package:Z99/presentation/controllers/result_controller.dart';
import 'package:get/get.dart';
import '../../widgets/audio_result_widget.dart';

class ResultPage extends StatelessWidget {
  final String prompt, model, ratio, modelType;
  final int sessionId;
  final Map<String, dynamic> initialParams;

  const ResultPage({
    super.key,
    required this.prompt,
    required this.model,
    required this.ratio,
    required this.modelType,
    required this.sessionId,
    this.initialParams = const {},
  });

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(
      ResultController(
        sessionId: sessionId,
        modelType: modelType,
        initialParams: initialParams,
      ),
      tag: sessionId.toString(),
    );

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Get.back(),
        ),
        title: Text(
          modelType
              .replaceAll("_", " ")
              .split(' ')
              .map((str) => str[0].toUpperCase() + str.substring(1))
              .join(' '),
          style: GoogleFonts.inter(color: Colors.white, fontSize: 20.sp),
        ),
        centerTitle: true,
        actions: [
          Container(
            margin: EdgeInsets.only(right: 16.w),
            height: 32.h,
            padding: EdgeInsets.symmetric(horizontal: 12.w),
            decoration: BoxDecoration(
              color: const Color(0xFF1C2C4D).withOpacity(0.5),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.bolt, color: Colors.amber, size: 16),
                SizedBox(width: 4.w),
                Obx(() {
                  final userController = Get.find<UserController>();
                  return Text(
                    "Credit: ${userController.credits.value.toString()}",
                    style: GoogleFonts.inter(
                      color: Colors.white,
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  );
                }),
              ],
            ),
          ),
        ],
      ),
      body: GlassBackground(
        child: SafeArea(
          child: Stack(
            children: [
              Column(
                children: [
                  SizedBox(height: 20.h),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(24.r),
                        child: Stack(
                          children: [
                            Obx(() {
                              if (controller.isProcessing.value) {
                                return Container(
                                  width: double.infinity,
                                  height: double.infinity,
                                  color: Colors.black26,
                                  child: Center(
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        const CircularProgressIndicator(
                                          color: Colors.white,
                                        ),
                                        SizedBox(height: 20.h),
                                        Text(
                                          controller.wsService.isConnected
                                              ? "Generating your content..."
                                              : "Generating...",
                                          style: GoogleFonts.inter(
                                            color: Colors.white,
                                            fontSize: 16.sp,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              } else if (controller.error.value != null) {
                                return Container(
                                  height: 500.h,
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                    color: Colors.black.withOpacity(0.3),
                                    borderRadius: BorderRadius.circular(24.r),
                                  ),
                                  child: Center(
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.error_outline,
                                          color: Colors.redAccent,
                                          size: 48.r,
                                        ),
                                        SizedBox(height: 16.h),
                                        Padding(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 24.w,
                                          ),
                                          child: Text(
                                            controller.error.value!,
                                            textAlign: TextAlign.center,
                                            style: GoogleFonts.inter(
                                              color: Colors.white,
                                              fontSize: 16.sp,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ),
                                        SizedBox(height: 24.h),
                                        ElevatedButton(
                                          onPressed: () => Get.back(),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.white24,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(20.r),
                                            ),
                                          ),
                                          child: const Text(
                                            "Go Back",
                                            style: TextStyle(
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              } else if (controller.resultUrl.value != null) {
                                final url = controller.resultUrl.value!;
                                final lowerUrl = url.toLowerCase();

                                final isActuallyVideo =
                                    lowerUrl.endsWith('.mp4') ||
                                    lowerUrl.endsWith('.mov') ||
                                    lowerUrl.contains('.mp4?') ||
                                    lowerUrl.contains('.mov?');

                                final isActuallyAudio =
                                    lowerUrl.endsWith('.mp3') ||
                                    lowerUrl.endsWith('.wav') ||
                                    lowerUrl.contains('.mp3?') ||
                                    lowerUrl.contains('.wav?');

                                final isActuallyImage =
                                    lowerUrl.endsWith('.jpg') ||
                                    lowerUrl.endsWith('.jpeg') ||
                                    lowerUrl.endsWith('.png') ||
                                    lowerUrl.endsWith('.webp') ||
                                    lowerUrl.contains('.jpg?') ||
                                    lowerUrl.contains('.jpeg?') ||
                                    lowerUrl.contains('.png?') ||
                                    lowerUrl.contains('.webp?');

                                final isVideo =
                                    isActuallyVideo ||
                                    (modelType.toLowerCase().contains(
                                          "video",
                                        ) &&
                                        !isActuallyImage);

                                final isAudio =
                                    isActuallyAudio ||
                                    (modelType.toLowerCase().contains(
                                          "speech",
                                        ) &&
                                        !isActuallyImage &&
                                        !isActuallyVideo);

                                if (isVideo) {
                                  return controller.isVideoInitialized.value
                                      ? AspectRatio(
                                          aspectRatio: controller
                                              .videoController!
                                              .value
                                              .aspectRatio,
                                          child: VideoPlayer(
                                            controller.videoController!,
                                          ),
                                        )
                                      : const Center(
                                          child: CircularProgressIndicator(
                                            color: Colors.white,
                                          ),
                                        );
                                } else if (isAudio) {
                                  return AudioResultWidget(url: url);
                                } else {
                                  return Container(
                                    color: Colors.black.withOpacity(0.2),
                                    height: 500.h,
                                    child: Image.network(
                                      url,
                                      fit: BoxFit.contain,
                                    ),
                                  );
                                }
                              } else if (controller.textContent.value != null) {
                                return Container(
                                  height: 500.h,
                                  width: double.infinity,
                                  padding: EdgeInsets.all(24.w),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withOpacity(0.3),
                                    borderRadius: BorderRadius.circular(24.r),
                                  ),
                                  child: SingleChildScrollView(
                                    child: SelectableText(
                                      controller.textContent.value!,
                                      style: GoogleFonts.inter(
                                        color: Colors.white,
                                        fontSize: 16.sp,
                                        height: 1.5,
                                      ),
                                    ),
                                  ),
                                );
                              } else {
                                return Container(
                                  color: Colors.black.withOpacity(0.2),
                                  height: 500.h,
                                  width: double.infinity,
                                  child: Image.asset(
                                    "assets/image/1b.png",
                                    fit: BoxFit.contain,
                                  ),
                                );
                              }
                            }),
                            Positioned(
                              bottom: 0,
                              left: 0,
                              right: 0,
                              child: Container(
                                height: 100.h,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Colors.transparent,
                                      Colors.black.withOpacity(0.7),
                                    ],
                                  ),
                                ),
                              ),
                            ),

                            Obx(() {
                              final url = controller.resultUrl.value;
                              final lowerUrl = url?.toLowerCase() ?? '';
                              final isActuallyVideo =
                                  lowerUrl.endsWith('.mp4') ||
                                  lowerUrl.endsWith('.mov') ||
                                  lowerUrl.contains('.mp4?') ||
                                  lowerUrl.contains('.mov?');

                              final isActuallyImage =
                                  lowerUrl.endsWith('.jpg') ||
                                  lowerUrl.endsWith('.jpeg') ||
                                  lowerUrl.endsWith('.png') ||
                                  lowerUrl.endsWith('.webp') ||
                                  lowerUrl.contains('.jpg?') ||
                                  lowerUrl.contains('.jpeg?') ||
                                  lowerUrl.contains('.png?') ||
                                  lowerUrl.contains('.webp?');

                              // Only treat as video if extension matches OR it's a video model AND not an obvious image
                              final isVideo =
                                  url != null &&
                                  (isActuallyVideo ||
                                      (modelType.toLowerCase().contains(
                                            "video",
                                          ) &&
                                          !isActuallyImage));

                              if (isVideo) {
                                return Positioned(
                                  bottom: 20.h,
                                  left: 20.w,
                                  right: 20.w,
                                  child: Row(
                                    children: [
                                      GestureDetector(
                                        onTap: () =>
                                            controller.toggleVideoPlay(),
                                        child: Container(
                                          padding: EdgeInsets.all(12.w),
                                          decoration: BoxDecoration(
                                            color: Colors.white.withOpacity(
                                              0.3,
                                            ),
                                            shape: BoxShape.circle,
                                          ),
                                          child:
                                              controller
                                                  .isVideoInitialized
                                                  .value
                                              ? Icon(
                                                  controller
                                                          .videoController!
                                                          .value
                                                          .isPlaying
                                                      ? Icons.pause
                                                      : Icons.play_arrow,
                                                  color: Colors.white,
                                                  size: 32.r,
                                                )
                                              : const SizedBox.shrink(),
                                        ),
                                      ),
                                      SizedBox(width: 16.w),
                                      // Column(
                                      //   crossAxisAlignment:
                                      //       CrossAxisAlignment.start,
                                      //   children: [
                                      //     Text(
                                      //       "Duration",
                                      //       style: GoogleFonts.inter(
                                      //         color: Colors.white70,
                                      //         fontSize: 12.sp,
                                      //       ),
                                      //     ),
                                      //     Text(
                                      //       "0:05",
                                      //       style: GoogleFonts.inter(
                                      //         color: Colors.white,
                                      //         fontSize: 18.sp,
                                      //         fontWeight: FontWeight.bold,
                                      //       ),
                                      //     ),
                                      //   ],
                                      // ),
                                    ],
                                  ),
                                );
                              }
                              return const SizedBox.shrink();
                            }),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 100.h),
                ],
              ),
              Obx(() {
                if (controller.resultUrl.value == null) {
                  return const SizedBox.shrink();
                }

                return Positioned(
                  bottom: 30.h,
                  left: 15.w,
                  right: 15.w,
                  child: Row(
                    children: [
                      Expanded(
                        flex: 1,
                        child: SizedBox(
                          height: 56.h,
                          child: ElevatedButton(
                            onPressed: () {
                              showModalBottomSheet(
                                context: context,
                                backgroundColor: Colors.transparent,
                                barrierColor: Colors.transparent.withOpacity(
                                  0.7,
                                ),
                                isScrollControlled: true,
                                builder: (_) => ShareOptionsBottomSheet(
                                  resultUrl: controller.resultUrl.value,
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              elevation: 0,
                              shadowColor: Colors.transparent,
                              padding: EdgeInsets.zero,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(28.r),
                              ),
                            ),
                            child: Ink(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    const Color(0XFFB451C6).withOpacity(0.8),
                                    const Color(0XFF8B61F2).withOpacity(0.8),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(28.r),
                              ),
                              child: const Center(
                                child: Icon(Icons.share, color: Colors.white),
                              ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Expanded(
                        flex: 4,
                        child: SizedBox(
                          height: 56.h,
                          child: ElevatedButton(
                            onPressed: () {
                              if (controller.resultUrl.value != null) {
                                DownloadService.downloadFile(
                                  controller.resultUrl.value!,
                                  context,
                                );
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text("Result not ready"),
                                  ),
                                );
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              elevation: 0,
                              shadowColor: Colors.transparent,
                              padding: EdgeInsets.zero,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(28.r),
                              ),
                            ),
                            child: Ink(
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  begin: Alignment.centerLeft,
                                  end: Alignment.centerRight,
                                  colors: [
                                    Color(0XFFB451C6),
                                    Color(0XFF8B61F2),
                                    Color(0XFF8AB9CE),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(28.r),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(
                                    Icons.download,
                                    color: Colors.white,
                                  ),
                                  SizedBox(width: 6.w),
                                  Flexible(
                                    child: Padding(
                                      padding: EdgeInsets.symmetric(
                                        vertical: 10.h,
                                      ),
                                      child: Text(
                                        "Download Now",
                                        overflow: TextOverflow.ellipsis,
                                        maxLines: 1,
                                        style: GoogleFonts.inter(
                                          fontSize: 14.sp,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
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
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}

class ShareOptionsBottomSheet extends StatelessWidget {
  final String? resultUrl;
  const ShareOptionsBottomSheet({super.key, this.resultUrl});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white30,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Text(
                      "Share Creation",
                      style: GoogleFonts.inter(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _ShareItem(
                          icon: Icons.link,
                          label: "Copy Link",
                          onTap: () => Get.back(),
                        ),

                        _ShareItem(
                          icon: Icons.more_horiz,
                          label: "More",
                          onTap: () => Get.back(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ShareItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ShareItem({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: Colors.white, size: 28),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: GoogleFonts.inter(color: Colors.white70, fontSize: 13),
          ),
        ],
      ),
    );
  }
}
