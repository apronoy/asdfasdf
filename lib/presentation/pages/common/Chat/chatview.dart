import 'package:Z99/presentation/pages/add/choose_creation_view.dart';
import 'package:Z99/presentation/pages/common/Chat/widgets/modelChatView.dart';
import 'package:Z99/presentation/pages/common/Chat/widgets/top_sections.dart';
import 'package:Z99/presentation/pages/common/chat_model/tools_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../presentation/controllers/user_controller.dart';
import '../../../../presentation/controllers/chat_controller.dart';
import '../../../../theams/app_color.dart';
import '../../../widgets/glass_background.dart';


class ChatView extends StatefulWidget {
  const ChatView({super.key});

  @override
  State<ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<ChatView> {
  @override
  void initState() {
    super.initState();
    Get.put(ChatController());
  }

  void showModelSelectionSheet(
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false, // Fix double padding overflow
      body: GlassBackground(
        child: SafeArea(
          child: Column(
            children: [
              const TopSection(),
              Expanded(
                child: SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  child: Padding(
                    padding: EdgeInsets.only(
                      top: 160.h,
                      bottom: MediaQuery.of(context).viewInsets.bottom + 20.h,
                      left: 20.w,
                      right: 20.w,
                    ),
                    child: Column(
                      children: [
                        Center(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Text(
                                "Hi, I'm Z99",
                                style: GoogleFonts.inter(
                                  color: Colors.white,
                                  fontSize: 22.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                "How can I help you today?",
                                style: GoogleFonts.inter(
                                  color: Colors.white70,
                                  fontSize: 14.sp,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 20.h),
                        GestureDetector(
                          onTap: () => showModelSelectionSheet(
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
                                    onPressed: () => showModelSelectionSheet(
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
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}



