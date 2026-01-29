import 'dart:ui';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:Z99/presentation/pages/home/video_prompt_page.dart';
import 'package:Z99/presentation/widgets/glass_background.dart';
import 'package:Z99/theams/app_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:Z99/presentation/controllers/user_controller.dart';
import 'package:Z99/presentation/controllers/home_page_controller.dart';
import 'package:Z99/data/models/image_model.dart';
import 'package:Z99/presentation/pages/add/prompt_input.dart';
import '../../controllers/chat_controller.dart';
import '../add/choose_creation_view.dart';
import '../common/Chat/widgets/modelChatView.dart';
import '../common/Coin/coin_purchase.dart';
import '../common/chat_model/tools_page.dart';
import 'invite/invite_view.dart';

class HomeView extends StatelessWidget {
  final VoidCallback onChatInputTapped;

  const HomeView({super.key, required this.onChatInputTapped});

  @override
  Widget build(BuildContext context) {
    Get.put(HomePageController());

    return SafeArea(
      child: Scaffold(
        body: GlassBackground(
          child: SafeArea(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  const _TopSection(),
                  ChatInputBar(onTap: onChatInputTapped),
                  SizedBox(height: 16.h),
                  InviteFriendButton(
                    onTap: () => Get.to(() => const InviteFriendView()),
                  ),
                  SizedBox(height: 16.h),
                  const _TrendingSection(),
                  const _VideoModelsSection(),
                  const _VideoEffectsSection(),
                  SizedBox(height: 76.h),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class InviteFriendButton extends StatelessWidget {
  final VoidCallback? onTap;
  const InviteFriendButton({super.key, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 56.h,
        width: 357.w,
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18.r),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF1C2C4D),
              Color(0xFF1C2C4D),
              AppColor.textHint2Color,
            ],
          ),
        ),
        child: Row(
          children: [
            SvgPicture.asset("assets/icon/invite.svg"),
            SizedBox(width: 12.w),
            Expanded(
              child: Text(
                "Invite a friend get Video Credits",
                style: GoogleFonts.inter(
                  color: Colors.white,
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Icon(
              Icons.arrow_forward_outlined,
              size: 20.sp,
              color: Colors.white,
            ),
          ],
        ),
      ),
    );
  }
}

class _TrendingSection extends StatelessWidget {
  const _TrendingSection();

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<HomePageController>();

    return Obx(() {
      if (controller.isLoadingImageModels.value) {
        return SizedBox(
          height: 160.h,
          child: const Center(
            child: CircularProgressIndicator(color: Colors.white),
          ),
        );
      }

      if (controller.imageModels.isEmpty) return const SizedBox.shrink();

      return Column(
        children: [
          _SectionHeader(
            title: "Image Models",
            onTap: () => Get.to(
              () => _AllModelsPage(
                title: "Image Models",
                dynamicModels: controller.imageModels,
                imagePath: "assets/image/t1.png",
              ),
            ),
          ),
          SizedBox(
            height: 160.h,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.only(left: 16.w),
              itemCount: controller.imageModels.length,
              itemBuilder: (_, i) {
                return _CardItem(
                  imagePath: controller.imageModels[i].image,
                  model: controller.imageModels[i],
                );
              },
            ),
          ),
        ],
      );
    });
  }
}

class _VideoModelsSection extends StatelessWidget {
  const _VideoModelsSection();

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<HomePageController>();

    return Obx(() {
      if (controller.isLoadingVideoModels.value) {
        return SizedBox(
          height: 160.h,
          child: const Center(
            child: CircularProgressIndicator(color: Colors.white),
          ),
        );
      }

      if (controller.videoModels.isEmpty) return const SizedBox.shrink();

      return Column(
        children: [
          _SectionHeader(
            title: "Video Models",
            onTap: () => Get.to(
              () => _AllModelsPage(
                title: "Video Models",
                dynamicModels: controller.videoModels,
                imagePath: "assets/image/ai1.png",
              ),
            ),
          ),
          SizedBox(
            height: 160.h,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.only(left: 16.w),
              itemCount: controller.videoModels.length,
              itemBuilder: (_, i) {
                return _CardItem(
                  imagePath: controller.videoModels[i].image,
                  model: controller.videoModels[i],
                );
              },
            ),
          ),
        ],
      );
    });
  }
}

class _VideoEffectsSection extends StatelessWidget {
  const _VideoEffectsSection();

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<HomePageController>();

    return Obx(() {
      if (controller.isLoadingVideoEffectModels.value) {
        return SizedBox(
          height: 160.h,
          child: const Center(
            child: CircularProgressIndicator(color: Colors.white),
          ),
        );
      }

      if (controller.videoEffectModels.isEmpty) return const SizedBox.shrink();

      return Column(
        children: [
          _SectionHeader(
            title: "Video effects model",
            onTap: () => Get.to(
              () => _AllModelsPage(
                title: "Video effects Models",
                dynamicModels: controller.videoEffectModels,
                imagePath: "assets/image/1d.png",
              ),
            ),
          ),
          SizedBox(
            height: 160.h,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.only(left: 16.w),
              itemCount: controller.videoEffectModels.length,
              itemBuilder: (_, i) {
                return _CardItem(
                  imagePath: controller.textToImageModels.isNotEmpty
                      ? controller.textToImageModels[0].image
                      : "assets/image/1d.png",
                  model: controller.videoEffectModels[i],
                );
              },
            ),
          ),
        ],
      );
    });
  }
}

class _CardItem extends StatelessWidget {
  final String imagePath;
  final ImageModel model;
  const _CardItem({required this.imagePath, required this.model});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isSubscribed = Get.find<UserController>().isSubscribed.value;

      return GestureDetector(
        onTap: () {
          if (!isSubscribed) {
            Get.snackbar(
              "Upgrade Required",
              "Subscribe to unlock ${model.name} and more premium AI features!",
              backgroundColor: AppColor.topCreditColor,
              colorText: Colors.white,
              snackPosition: SnackPosition.BOTTOM,
            );
            return;
          }

          if (model.modelType == 'text_to_image' ||
              model.modelType == 'text_to_video') {
            Get.to(
              () => PromptInputPage(
                selectedModel: model.name,
                modelType: model.modelType ?? "text_to_image",
                provider: model.provider ?? "",
                modelId: model.id.toString(),
                baseCost: model.baseCost,
              ),
            );
          } else {
            Get.to(
              () => VideoEffectPromptPage(effectTitle: model.name),
              arguments: {'modelId': model.id, 'baseCost': model.baseCost},
            );
          }
        },
        child: Container(
          width: 140.w,
          margin: EdgeInsets.only(right: 12.w),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(16.r)),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16.r),
            child: Stack(
              fit: StackFit.expand,
              children: [
                CachedNetworkImage(
                  imageUrl: imagePath,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => const Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  ),
                  errorWidget: (context, url, error) => Container(
                    color: Colors.grey[800],
                    child: Center(child: Image.asset('assets/image/1d.png')),
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        Colors.black.withOpacity(0.6),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
                Positioned(
                  left: 8.w,
                  right: 8.w,
                  bottom: 10.h,
                  child: Text(
                    model.name,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(
                      color: isSubscribed ? Colors.white : Colors.white38,
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (!isSubscribed)
                  Positioned(
                    right: 8,
                    top: 8,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: Colors.black54,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.lock, color: Colors.amber, size: 14.sp),
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
    });
  }
}

class _AllModelsPage extends StatelessWidget {
  final String title;
  final List<ImageModel>? dynamicModels;
  final String imagePath;

  const _AllModelsPage({
    required this.title,
    this.dynamicModels,
    required this.imagePath,
  });

  @override
  Widget build(BuildContext context) {
    final int itemCount = dynamicModels?.length ?? 0;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColor.whiteColor),
          onPressed: () => Get.back(),
        ),
        title: Text(title),
        titleTextStyle: GoogleFonts.inter(
          color: AppColor.whiteColor,
          fontSize: 24.sp,
        ),
        centerTitle: true,
      ),
      body: GlassBackground(
        child: SafeArea(
          child: itemCount == 0
              ? const Center(
                  child: Text(
                    "No items found",
                    style: TextStyle(color: Colors.white),
                  ),
                )
              : GridView.builder(
                  padding: EdgeInsets.fromLTRB(16.w, 24.h, 16.w, 16.h),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12.h,
                    crossAxisSpacing: 12.w,
                    childAspectRatio: 0.75,
                  ),
                  itemCount: itemCount,
                  itemBuilder: (_, i) {
                    final model = dynamicModels![i];
                    return _CardItem(imagePath: model.image, model: model);
                  },
                ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback onTap;
  const _SectionHeader({required this.title, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: GoogleFonts.inter(
              color: Colors.white,
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          GestureDetector(
            onTap: onTap,
            child: Text(
              "See all",
              style: GoogleFonts.inter(
                color: AppColor.whiteLiteColor,
                fontSize: 14.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ChatInputBar extends StatelessWidget {
  final VoidCallback onTap;
  const ChatInputBar({super.key, required this.onTap});

  void _showModelSelectionSheet(
      BuildContext context,
      ChatController controller,
      ) {
    controller.fetchChatModels(
      forceRefresh: true,
    ); // Force refresh to get latest data from API
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF1E1B4B), Color(0xFF0F0F1A)],
            ),
            borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
          ),
          child: DraggableScrollableSheet(
            initialChildSize: 0.65,
            minChildSize: 0.52,
            maxChildSize: 0.96,
            expand: false,
            builder: (_, scrollController) {
              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 14, bottom: 12),
                    child: Container(
                      width: 48,
                      height: 6,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20.w),
                    child: Row(
                      children: [
                        Text(
                          "My Bots",
                          style: GoogleFonts.inter(
                            fontSize: 24.sp,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        const Spacer(),
                        InkWell(
                          onTap: () {
                            Get.to(const GptsToolsScreen());
                          },
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 12.w,
                              vertical: 8.h,
                            ),
                            decoration: BoxDecoration(
                              color: AppColor.textHint.withOpacity(0.25),
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SvgPicture.asset(
                                  "assets/icon/tool.svg",
                                  height: 18.h,
                                ),
                                SizedBox(width: 8.w),
                                Text(
                                  "AI Tools",
                                  style: GoogleFonts.inter(
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 16.h),

                  Expanded(
                    child: GridView.builder(
                      controller: scrollController,
                      padding: EdgeInsets.symmetric(
                        horizontal: 24.w,
                        vertical: 8.h,
                      ),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        mainAxisSpacing: 20.h,
                        crossAxisSpacing: 16.w,
                        childAspectRatio: 0.85,
                      ),
                      itemCount: controller.chatModels.length + 1,
                      itemBuilder: (context, index) {
                        if (index == controller.chatModels.length) {
                          return _buildCircularModelCard(
                            isPng: false,
                            pngPath: '',
                            modelName: 'Add Tools',
                            svgPath: 'assets/icon/plus.svg',
                            color: Colors.purple[600]!,
                            isSelected: false,
                            onTap: () {
                              Navigator.pop(sheetContext);
                              Get.to(() => ChooseCreationView());
                            },
                          );
                        }

                        final model = controller.chatModels[index];
                        final modelNameLower = model.name.toLowerCase();

                        String svgPath = '';
                        String pngPath = '';
                        bool isPng = false;
                        Color modelColor = Colors.indigo;

                        if (modelNameLower.contains('gemini') &&
                            modelNameLower.contains('flash')) {
                          pngPath = 'assets/image/gemini.png';
                          isPng = true;
                          modelColor = const Color(0xFF4285F4);
                        } else if (modelNameLower.contains('gemini')) {
                          svgPath = 'assets/icon/gemini.svg';
                          isPng = false;
                          modelColor = const Color(0xFF1A73E8);
                        } else if (modelNameLower.contains('deepseek')) {
                          svgPath = 'assets/icon/ds.svg';
                          isPng = false;
                          modelColor = const Color(0xFF673AB7);
                        } else {
                          pngPath = 'assets/image/gemini.png';
                          isPng = true;
                          modelColor = Colors.indigo;
                        }

                        return Obx(() {
                          final userSubscribed =
                              Get.find<UserController>().isSubscribed.value;
                          final bool isLocked =
                              !userSubscribed &&
                                  !model.name.toLowerCase().contains("z99") &&
                                  !(model.modelType == 'chat' &&
                                      model.modelId.toLowerCase().contains(
                                        "deepseek",
                                      ));

                          return _buildCircularModelCard(
                            modelName: model.name,
                            pngPath: pngPath,
                            svgPath: svgPath,
                            color: modelColor,
                            isSelected: false,
                            isPng: isPng,
                            isLocked: isLocked,
                            onTap: () {
                              Navigator.pop(sheetContext);
                              Future.delayed(
                                const Duration(milliseconds: 150),
                                    () {
                                  Get.to(
                                        () => ModelChatView(
                                      modelName: model.name,
                                      modelId: model.id,
                                    ),
                                  );
                                },
                              );
                            },
                          );
                        });
                      },
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<HomePageController>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(
        top: 160.h,
        bottom: keyboardHeight + 20.h,
        left: 20.w,
        right: 20.w,
      ),
      child: Column(
        children: [
          Center(
            child: Column(
              children: [
                Text(
                  "Hi, I'm Z99",
                  style: GoogleFonts.inter(
                    color: Colors.white,
                    fontSize: 22.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 6.h),
                Text(
                  "How can I help you today?",
                  style: GoogleFonts.inter(
                    color: AppColor.whiteLiteColor,
                    fontSize: 14.sp,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 20.h),
          GestureDetector(
            onTap: () => _showModelSelectionSheet(
              context,
              Get.find<ChatController>(),
            ),
            child: Obx(
                  () => Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 16.w,
                  vertical: 10.h,
                ),
                decoration: BoxDecoration(
                  color: AppColor.textHint2Color.withOpacity(
                    0.18,
                  ),
                  borderRadius: BorderRadius.circular(32.r),
                  border: Border.all(
                    color:
                    Get.find<ChatController>().isFocused.value
                        ? Colors.indigo
                        : AppColor.textHint2Color,
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: IgnorePointer(
                        child: TextField(
                          readOnly: true,
                          style: GoogleFonts.inter(
                            color: AppColor.whiteColor,
                          ),
                          decoration: InputDecoration(
                            hintText: "Ask me!",
                            border: InputBorder.none,
                            isDense: false,
                          ),
                        ),
                      ),
                    ),

                    IconButton(
                      icon: const Icon(
                        Icons.camera_alt,
                        color: Colors.white70,
                      ),
                      onPressed: () => _showModelSelectionSheet(
                        context,
                        Get.find<ChatController>(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
Widget _buildCircularModelCard({
  required String modelName,
  required String svgPath,
  required String pngPath,
  required Color color,
  required bool isSelected,
  required bool isPng,
  required VoidCallback onTap,
  bool isLocked = false,
}) {
  return GestureDetector(
    onTap: isLocked
        ? () => Get.snackbar(
      "Upgrade to Pro",
      "Subscribe to unlock $modelName and more premium features!",
      backgroundColor: AppColor.topCreditColor,
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
    )
        : onTap,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              width: 88.r,
              height: 88.r,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: isSelected
                    ? RadialGradient(
                  colors: [
                    color.withOpacity(0.45),
                    color.withOpacity(0.15),
                  ],
                  center: Alignment.topLeft,
                )
                    : null,
                color: isSelected ? null : Colors.white.withOpacity(0.06),
                border: Border.all(
                  color: isSelected ? color : Colors.transparent,
                  width: 2.5,
                ),
                boxShadow: isSelected
                    ? [
                  BoxShadow(
                    color: color.withOpacity(0.4),
                    blurRadius: 16,
                    spreadRadius: 2,
                  ),
                ]
                    : null,
              ),
              child: Center(
                child: isPng
                    ? Image.asset(pngPath, height: 48.r, width: 48.r)
                    : SvgPicture.asset(svgPath, height: 48.r, width: 48.r),
              ),
            ),
            if (isLocked)
              Positioned(
                right: 4,
                top: 4,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: Colors.black54,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.lock, color: Colors.amber, size: 16.r),
                ),
              ),
          ],
        ),
        SizedBox(height: 10.h),
        Expanded(
          child: Text(
            modelName,
            style: GoogleFonts.inter(
              color: isLocked
                  ? Colors.white38
                  : (isSelected ? Colors.white : Colors.white70),
              fontSize: 13.sp,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            ),
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            // maxLines: ,
          ),
        ),
      ],
    ),
  );
}

class _TopSection extends StatelessWidget {
  const _TopSection();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 12.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Image.asset("assets/image/logo.png", height: 40.h),
              // SizedBox(
              //   height: 40.h,
              //   child: SvgPicture.asset(
              //     'assets/image/app_logo.svg',

              //     color: Colors.white,
              //   ),
              // ),
              GestureDetector(
                onTap: () => _showFreeCoinsBottomSheet(context),
                child: Container(
                  height: 36.h,
                  padding: EdgeInsets.symmetric(horizontal: 14.w),
                  decoration: BoxDecoration(
                    color: AppColor.topCreditColor.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(7.r),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SvgPicture.asset("assets/image/sprk.svg", height: 20.h),
                      SizedBox(width: 8.w),
                      Obx(() {
                        final userCredits =
                            Get.find<UserController>().credits.value;
                        return Text(
                          "Coins: ${userCredits.toString().padLeft(2, '0')}",
                          style: GoogleFonts.inter(
                            color: Colors.white,
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 20.h),
        ],
      ),
    );
  }
}

void _showFreeCoinsBottomSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) {
      return BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          height: MediaQuery.of(sheetContext).size.height * 0.88,
          decoration: BoxDecoration(
            color: AppColor.textHint2Color.withOpacity(0.14),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
          ),
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(10.w, 6.h, 10.w, 8.h),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(width: 40),
                    Container(
                      width: 50.w,
                      height: 5.h,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        color: AppColor.whiteColor,
                      ),
                    ),

                    SizedBox(width: 35.w),

                    // GestureDetector(
                    //   onTap: () => Get.back(),
                    //   child: Container(
                    //     padding: EdgeInsets.all(10.r),
                    //     decoration: BoxDecoration(
                    //       color: Colors.white.withOpacity(0.12),

                    //     ),
                    //     child: SizedBox()
                    //   ),
                    // ),
                  ],
                ),
              ),
              const Expanded(child: CoinPurchasePage(isshowbtn: false)),
            ],
          ),
        ),
      );
    },
  );
}
